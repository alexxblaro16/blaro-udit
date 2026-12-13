<#
  probar-instalacion.ps1 · Prueba completa de una ISO de Blaro-UDIT en VirtualBox, sin tocar nada.

  1. Arranca la ISO en una máquina virtual con un disco vacío.
  2. Cuando llega al inicio de sesión, entra en una consola (tty2) y ejecuta
     blaro-instalar-texto sobre el disco; la salida va al puerto serie.
  3. Apaga, quita la ISO y arranca desde el disco (capturas de GRUB, Plymouth y LightDM).
  4. Entra con el usuario creado y ejecuta blaro-pruebas (métricas, sin marca de Ubuntu,
     herramientas y robot); el resultado queda en el fichero del puerto serie.

  Uso:
    tools\probar-instalacion.ps1 -Iso out\blaro-udit-0.2.0-aula-amd64.iso
    tools\probar-instalacion.ps1 -Iso ... -Firmware bios -Modo robot
  Resultado: out\instalacion-<nombre>\ (capturas y serie.txt)
#>
param(
  [Parameter(Mandatory = $true)][string]$Iso,
  [ValidateSet("efi", "bios")][string]$Firmware = "efi",
  [ValidateSet("aula", "robot")][string]$Modo = "aula",
  [string]$Nombre = "",
  [string]$Usuario = "alumno",
  [string]$Clave = "udit2026",
  # VM en una ventana visible en vez de sin ventana: con el PC sin usar, Windows deja sin CPU a los
  # procesos de fondo y la VM se congelaba minutos (13/12: «Guest seems to be unresponsive» 524 s)
  [switch]$Ventana
)
$ErrorActionPreference = "Stop"
$vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$aqui = Split-Path $MyInvocation.MyCommand.Path
if (-not $Nombre) { $Nombre = "Blaro-UDIT-instalada-$Firmware-$Modo" }
$Iso = (Resolve-Path $Iso).Path
$dir = Join-Path (Split-Path $Iso) "instalacion-$Nombre"
New-Item -ItemType Directory -Force $dir | Out-Null
$serie = Join-Path $dir "serie.txt"
function VB { $ErrorActionPreference = "Continue"; (& $vbox @args 2>&1 | ForEach-Object { "$_" }) -join "`n" }
function Teclado { param([string]$Texto = "", [switch]$Intro, [int]$Tty = 0, [int]$Espera = 2)
  $a = @{ Vm = $Nombre; Espera = $Espera }
  if ($Texto) { $a.Texto = $Texto }; if ($Intro) { $a.Intro = $true }; if ($Tty) { $a.Tty = $Tty }
  & (Join-Path $aqui "vm-teclado.ps1") @a }
# Ojo: PowerShell no distingue mayúsculas, así que el parámetro no puede llamarse $nombre (pisaría $Nombre, la VM)
function Captura([string]$fichero) { $f = Join-Path $dir $fichero; VB controlvm $Nombre screenshotpng $f | Out-Null; $f }
function Paso([string]$t) { Write-Host ("[{0:HH:mm:ss}] {1}" -f (Get-Date), $t) -ForegroundColor Yellow }

# Espera a una pantalla gráfica "llena" (el inicio de sesión pesa más de 150 KB en PNG)
function EsperaPantalla([int]$max, [string]$prefijo) {
  $ini = Get-Date; $previos = @()
  while (((Get-Date) - $ini).TotalSeconds -lt $max) {
    Start-Sleep 10
    $t = [int]((Get-Date) - $ini).TotalSeconds
    $f = Captura ("{0}-{1:D3}s.png" -f $prefijo, $t)
    # Escritorio: captura gráfica (> 100 KB) que ya no cambia (tres seguidas con menos de un 2 % de
    # diferencia: el reloj del panel cambia unos bytes). Antes se pedían más de 150 KB y, con el fondo
    # del logo nuevo (más oscuro, comprime mejor: 144 KB), el escritorio no se reconocía nunca.
    # Mínimo 90 s: el menú de GRUB también es una pantalla gráfica quieta de más de 100 KB.
    $previos = @($previos + (Get-Item $f).Length | Select-Object -Last 3); $m = $previos | Measure-Object -Minimum -Maximum
    if ($t -gt 90 -and $previos.Count -eq 3 -and $m.Minimum -gt 100000 -and ($m.Maximum - $m.Minimum) -lt 0.02 * $m.Minimum) { return $t - 20 }
  }
  throw "No ha llegado a la pantalla de inicio de sesión en $max s"
}
# Sin escritorio (modo robot) no hay pantalla "llena": se espera a que la consola deje de
# cambiar (tres capturas seguidas casi del mismo tamaño; el cursor que parpadea cambia unos
# pocos bytes, Plymouth y los mensajes de arranque cambian mucho más)
function EsperaConsola([int]$max, [string]$prefijo) {
  $ini = Get-Date; $previos = @()
  while (((Get-Date) - $ini).TotalSeconds -lt $max) {
    Start-Sleep 10
    $t = [int]((Get-Date) - $ini).TotalSeconds
    $f = Captura ("{0}-{1:D3}s.png" -f $prefijo, $t)
    $previos = @($previos + (Get-Item $f).Length | Select-Object -Last 3)
    $m = $previos | Measure-Object -Minimum -Maximum
    # Ojo con dos pantallas que también parecen quietas: la negra del principio (unos 2 KB) y la
    # de carga de Plymouth (unos 80 KB; su animación cambia pocos bytes). La consola de texto con
    # el inicio de sesión pesa unos 9 KB: se exige estar entre 5 y 30 KB.
    if ($t -gt 40 -and $previos.Count -eq 3 -and ($m.Maximum - $m.Minimum) -lt 200 -and
        $m.Minimum -gt 5000 -and $m.Maximum -lt 30000) { return $t - 20 }
  }
  throw "La consola no se ha quedado quieta en $max s"
}
function EsperaInicio([int]$max, [string]$prefijo) {
  if ($Modo -eq "aula") { EsperaPantalla $max $prefijo } else { EsperaConsola $max $prefijo }
}
# Espera a que aparezca un texto en el puerto serie
function EsperaSerie([string]$texto, [int]$max) {
  $ini = Get-Date
  while (((Get-Date) - $ini).TotalSeconds -lt $max) {
    Start-Sleep 10
    if ((Test-Path $serie) -and (Select-String -Path $serie -SimpleMatch $texto -Quiet)) { return }
  }
  throw "No ha aparecido «$texto» en el puerto serie en $max s"
}
function EntraEnConsola([string]$u, [string]$clave) {
  # Al aparecer LightDM el sistema sigue arrancando (autologin, X): si se teclea ya, se pierde
  Start-Sleep 30
  Teclado -Tty 2 -Espera 5
  Teclado -Texto $u -Intro -Espera 3
  if ($clave) { Teclado -Texto $clave -Intro -Espera 5 }
  # El mensaje de bienvenida tarda: lo que se teclee antes de que salga el indicador se
  # traduce ya con el teclado español, aunque luego se ejecute después de «loadkeys us»
  # (13/12: con 12 s no bastó en la sesión en vivo del robot y el vigilante salió con símbolos cambiados)
  Start-Sleep 25
  # VirtualBox teclea con la distribución de EE. UU.; la consola usa la española
  # Hasta cambiar la distribución solo se teclean letras, números y espacios (iguales en las dos)
  Teclado -Texto "sudo loadkeys us" -Intro -Espera 8
  if ($clave) { Teclado -Texto $clave -Intro -Espera 4 }
  Teclado -Texto "export SYSTEMD_PAGER=cat" -Intro
}

# ---------------------------------------------------------------- 1. sesión en vivo
Paso "1/4 Arrancando la ISO con un disco vacío de 40 GB ($Firmware)"
& (Join-Path $aqui "probar-vm.ps1") -Iso $Iso -Firmware $Firmware -Nombre $Nombre -Disco 40 `
  -Segundos 20 -Intervalo 10 -NoApagar -Serie $serie -Capturas $dir -Ventana:$Ventana
$t = EsperaInicio 900 "1-vivo"
Paso "   Inicio de sesión en vivo a los ~$t s"

# ---------------------------------------------------------------- 2. instalación
Paso "2/4 Instalando con blaro-instalar-texto (modo $Modo)"
EntraEnConsola "blaro" ""
# Vigilante: cada 5 s, memoria y procesos que más gastan, al puerto serie (por si se cuelga)
Teclado -Texto "(while sleep 5; do { date +%T; free -m | sed -n 2,3p; ps -eo pid,pcpu,rss,args --sort=-pcpu | head -6 | cut -c1-150; } | sudo tee -a /dev/ttyS0 >/dev/null; done) &" -Intro
Teclado -Texto "sudo blaro-instalar-texto --disco /dev/sda --usuario $Usuario --equipo robot-prueba --clave $Clave --modo $Modo --si 2>&1 | sudo tee /dev/ttyS0; echo FIN-INSTALACION `${PIPESTATUS[0]} | sudo tee /dev/ttyS0" -Intro
EsperaSerie "FIN-INSTALACION" 2400
Captura "2-instalado.png" | Out-Null
$fin = Select-String -Path $serie -Pattern "FIN-INSTALACION (\d+)" | Select-Object -Last 1
if (-not $fin -or $fin.Matches[0].Groups[1].Value -ne "0") { throw "La instalación ha fallado: mira $serie" }
Paso "   Instalación correcta"

# ---------------------------------------------------------------- 3. primer arranque desde el disco
Paso "3/4 Arrancando desde el disco (sin la ISO)"
VB controlvm $Nombre poweroff | Out-Null; Start-Sleep 4
VB storageattach $Nombre --storagectl SATA --port 0 --device 0 --type dvddrive --medium emptydrive | Out-Null
VB startvm $Nombre --type $(if ($Ventana) { "gui" } else { "headless" }) | Out-Null
$ini = Get-Date
foreach ($s in 5, 10, 15, 20, 30) { Start-Sleep 5; Captura ("3-disco-{0:D3}s.png" -f [int]((Get-Date) - $ini).TotalSeconds) | Out-Null }
$t = EsperaInicio 600 "3-disco"; Paso "   Inicio de sesión a los ~$t s"

# ---------------------------------------------------------------- 4. pruebas dentro del sistema instalado
Paso "4/4 blaro-pruebas en el sistema instalado"
EntraEnConsola $Usuario $Clave
Teclado -Texto "blaro-pruebas serie > /dev/null 2>&1" -Intro
EsperaSerie "FIN BLARO-PRUEBAS" 900
Captura "4-pruebas.png" | Out-Null
VB controlvm $Nombre poweroff | Out-Null
Paso "Hecho. Resultados en $dir"
