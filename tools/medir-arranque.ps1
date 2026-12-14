<#
  medir-arranque.ps1 · Arranca N veces una VM de Blaro-UDIT ya instalada y mide cada arranque.

  El primer arranque tras instalar hace trabajo que no se repite (y en VirtualBox sobre Hyper-V
  varía mucho según la carga del PC), así que el informe compara el segundo y siguientes, igual
  que con Kali. Cada vuelta: enciende, espera al inicio de sesión, entra en tty2, ejecuta
  «blaro-pruebas metricas» y lo vuelca al puerto serie; después apaga.

  Uso:
    tools\medir-arranque.ps1 -Vm ... -Veces 1 -Orden "journalctl -b -u NetworkManager --no-pager"   # diagnóstico
    tools\medir-arranque.ps1 -Vm Blaro-UDIT-instalada-efi-robot -Modo robot -Veces 3
  Resultado: out\arranques-<vm>\serie-N.txt y un resumen en pantalla (y en resumen.txt)
#>
param(
  [Parameter(Mandatory = $true)][string]$Vm,
  [ValidateSet("aula", "robot")][string]$Modo = "robot",
  [int]$Veces = 3,
  [string]$Usuario = "alumno",
  [string]$Clave = "udit2026",
  # Orden que se ejecuta en cada arranque (por defecto, las métricas); su salida va al puerto serie.
  # Sirve también para diagnósticos: -Orden "journalctl -b -u NetworkManager" -Veces 1
  [string]$Orden = "blaro-pruebas metricas",
  [switch]$Ventana   # VM en ventana visible (ver probar-instalacion.ps1)
)
$ErrorActionPreference = "Stop"
$vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$aqui = Split-Path $MyInvocation.MyCommand.Path
$dir = Join-Path (Join-Path (Split-Path $aqui) "out") "arranques-$Vm"
New-Item -ItemType Directory -Force $dir | Out-Null
function VB { $ErrorActionPreference = "Continue"; (& $vbox @args 2>&1 | ForEach-Object { "$_" }) -join "`n" }
function Teclado { param([string]$Texto = "", [switch]$Intro, [int]$Tty = 0, [int]$Espera = 2)
  $a = @{ Vm = $Vm; Espera = $Espera }
  if ($Texto) { $a.Texto = $Texto }; if ($Intro) { $a.Intro = $true }; if ($Tty) { $a.Tty = $Tty }
  & (Join-Path $aqui "vm-teclado.ps1") @a }
function Captura([string]$f) { $f = Join-Path $dir $f; VB controlvm $Vm screenshotpng $f | Out-Null; $f }
# Tamaño de una captura; 0 si no se pudo hacer (la VM aún arrancando o su ventana abriéndose)
function Tam([string]$f) { if (Test-Path $f) { (Get-Item $f).Length } else { 0 } }
# Con la VM en ventana, al apagarla la sesión tarda unos segundos en cerrarse y un «startvm»
# inmediato falla: se espera a que VirtualBox la dé por apagada del todo
function EsperaApagada { for ($k = 0; $k -lt 60; $k++) {
    if ((VB showvminfo $Vm --machinereadable) -match 'VMState="(poweroff|aborted|saved)"') { Start-Sleep 5; return }
    Start-Sleep 2 } }
# Mismos criterios que probar-instalacion.ps1: pantalla gráfica llena (aula) o consola quieta (robot)
function EsperaInicio([int]$max, [string]$prefijo) {
  $ini = Get-Date; $previos = @()
  while (((Get-Date) - $ini).TotalSeconds -lt $max) {
    Start-Sleep 10
    $t = [int]((Get-Date) - $ini).TotalSeconds
    $f = Captura ("{0}-{1:D3}s.png" -f $prefijo, $t); $l = Tam $f
    $previos = @($previos + $l | Select-Object -Last 3); $m = $previos | Measure-Object -Minimum -Maximum
    # Escritorio: captura gráfica (> 100 KB) que ya no cambia (tres seguidas con menos de un 2 % de
    # diferencia: el reloj del panel cambia unos bytes). Antes se pedían más de 150 KB y, con el fondo
    # del logo nuevo (más oscuro, comprime mejor: 144 KB), el escritorio no se reconocía nunca.
    # Mínimo 90 s: el menú de GRUB también es una pantalla gráfica quieta de más de 100 KB.
    if ($Modo -eq "aula") { if ($t -gt 90 -and $previos.Count -eq 3 -and $m.Minimum -gt 100000 -and ($m.Maximum - $m.Minimum) -lt 0.02 * $m.Minimum) { return $t - 20 } ; continue }
    if ($t -gt 40 -and $previos.Count -eq 3 -and ($m.Maximum - $m.Minimum) -lt 200 -and
        $m.Minimum -gt 5000 -and $m.Maximum -lt 30000) { return $t - 20 }
  }
  throw "No ha llegado al inicio de sesión en $max s"
}

$resumen = @()
for ($i = 1; $i -le $Veces; $i++) {
  $serie = Join-Path $dir "serie-$i.txt"
  if (Test-Path $serie) { Remove-Item $serie }
  Write-Host ("[{0:HH:mm:ss}] Arranque {1} de {2}" -f (Get-Date), $i, $Veces) -ForegroundColor Yellow
  # Primero esperar a que esté apagada: con la sesión aún abierta, modifyvm no cambia nada
  EsperaApagada
  VB modifyvm $Vm --uart1 0x3F8 4 --uartmode1 file $serie | Out-Null
  VB startvm $Vm --type $(if ($Ventana) { "gui" } else { "headless" }) | Out-Null
  EsperaInicio 600 "$i-arranque" | Out-Null
  Start-Sleep 30
  Teclado -Tty 2 -Espera 5
  Teclado -Texto $Usuario -Intro -Espera 3
  Teclado -Texto $Clave -Intro -Espera 25
  Teclado -Texto "sudo loadkeys us" -Intro -Espera 4
  Teclado -Texto $Clave -Intro -Espera 8
  Teclado -Texto "{ $Orden; echo; sync; echo FIN BLARO-PRUEBAS; } 2>&1 | cut -c1-220 | sudo tee /dev/ttyS0 >/dev/null" -Intro -Espera 5
  $ini = Get-Date
  while (-not ((Test-Path $serie) -and (Select-String -Path $serie -SimpleMatch "FIN BLARO-PRUEBAS" -Quiet))) {
    if (((Get-Date) - $ini).TotalSeconds -gt 300) { throw "blaro-pruebas no ha terminado en 5 min (arranque $i)" }
    Start-Sleep 10
  }
  # «sync» antes de FIN: el apagado es en caliente (como desenchufar) y el 14/12 dejó cortado a 60 MiB
  # un índice de APT que el sistema había descargado en segundo plano y aún no había escrito entero
  VB controlvm $Vm poweroff | Out-Null; Start-Sleep 5
  $t = Get-Content $serie -Raw
  $linea = ([regex]::Match($t, "Startup finished in [^\r\n]*")).Value
  $ram = ([regex]::Match($t, "RAM en reposo:\s*(\d+) MB")).Groups[1].Value
  $resumen += "Arranque ${i}: $linea · RAM $ram MB"
}
$resumen | Tee-Object -FilePath (Join-Path $dir "resumen.txt")
