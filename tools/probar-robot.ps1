<#
  probar-robot.ps1 · Fase 3: prueba del perfil Robot en una VM ya instalada, con un Arduino simulado.

  - Conecta el segundo puerto serie de la VM (/dev/ttyS1 dentro) a un puerto TCP del PC y lanza
    tools\arduino-falso.py, que responde como el sketch tests\arduino\eco_blaro.
  - Enciende la VM, entra en tty2 y ejecuta «blaro-robot-check --serie --puerto /dev/ttyS1».
    La salida va al primer puerto serie (un fichero de Windows).
  - Cronometra desde que se enciende hasta que el resultado está listo (RNF-05: ROS 2 operativo,
    talker/listener, en menos de 5 min desde el arranque).

  Uso:
    tools\probar-robot.ps1 -Vm Blaro-UDIT-instalada-efi-robot -Ventana
  Resultado: out\robot-<vm>\serie.txt, arduino-falso.log y resumen.txt
#>
param(
  [Parameter(Mandatory = $true)][string]$Vm,
  [string]$Usuario = "alumno",
  [string]$Clave = "udit2026",
  [int]$PuertoTcp = 2323,
  [switch]$Ventana   # VM en ventana visible: sin ventana Windows puede dejarla sin CPU
)
$ErrorActionPreference = "Stop"
$vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$aqui = Split-Path $MyInvocation.MyCommand.Path
$dir = Join-Path (Join-Path (Split-Path $aqui) "out") "robot-$Vm"
New-Item -ItemType Directory -Force $dir | Out-Null
$serie = Join-Path $dir "serie.txt"; $regArduino = Join-Path $dir "arduino-falso.log"
foreach ($f in $serie, $regArduino) { if (Test-Path $f) { Remove-Item $f } }
function VB { $ErrorActionPreference = "Continue"; (& $vbox @args 2>&1 | ForEach-Object { "$_" }) -join "`n" }
function Teclado { param([string]$Texto = "", [switch]$Intro, [int]$Tty = 0, [int]$Espera = 2)
  $a = @{ Vm = $Vm; Espera = $Espera }
  if ($Texto) { $a.Texto = $Texto }; if ($Intro) { $a.Intro = $true }; if ($Tty) { $a.Tty = $Tty }
  & (Join-Path $aqui "vm-teclado.ps1") @a }
function Tam([string]$f) { if (Test-Path $f) { (Get-Item $f).Length } else { 0 } }
function Hora { "{0:HH:mm:ss}" -f (Get-Date) }

if ((VB showvminfo $Vm --machinereadable) -notmatch 'VMState="(poweroff|aborted|saved)"') { throw "La VM $Vm está encendida: apágala antes" }
# COM1 -> fichero (salida de las pruebas); COM2 -> TCP (el «Arduino»)
VB modifyvm $Vm --uart1 0x3F8 4 --uartmode1 file $serie | Out-Null
VB modifyvm $Vm --uart2 0x2F8 3 --uartmode2 tcpserver $PuertoTcp | Out-Null

$py = (Get-Command python -ErrorAction Stop).Source
$arduino = Start-Process $py -ArgumentList ('-I "{0}" --puerto {1} --registro "{2}" --minutos 30' -f (Join-Path $aqui "arduino-falso.py"), $PuertoTcp, $regArduino) -WindowStyle Hidden -PassThru
# Rutas con espacios: Start-Process de PowerShell 5.1 no las entrecomilla solo (el 14/12 el
# simulador no arrancaba y la prueba daba «sin respuesta»). Se comprueba que está vivo.
Start-Sleep 3
if ($arduino.HasExited -or -not (Test-Path $regArduino)) { throw "El Arduino simulado no ha arrancado" }
try {
  Write-Host "[$(Hora)] Encendiendo $Vm (Arduino simulado en el puerto $PuertoTcp, proceso $($arduino.Id))" -ForegroundColor Yellow
  $t0 = Get-Date
  VB startvm $Vm --type $(if ($Ventana) { "gui" } else { "headless" }) | Out-Null

  # Inicio de sesión de consola: captura pequeña y quieta (mismo criterio que medir-arranque.ps1)
  $previos = @()
  while ($true) {
    Start-Sleep 10
    $t = [int]((Get-Date) - $t0).TotalSeconds
    if ($t -gt 600) { throw "No ha llegado al inicio de sesión en 10 min" }
    $f = Join-Path $dir ("arranque-{0:D3}s.png" -f $t); VB controlvm $Vm screenshotpng $f | Out-Null
    $previos = @($previos + (Tam $f) | Select-Object -Last 3); $m = $previos | Measure-Object -Minimum -Maximum
    if ($t -gt 40 -and $previos.Count -eq 3 -and ($m.Maximum - $m.Minimum) -lt 200 -and $m.Minimum -gt 5000 -and $m.Maximum -lt 30000) { break }
  }
  Write-Host "[$(Hora)] Inicio de sesión listo a los $t s" -ForegroundColor Yellow
  Teclado -Tty 2 -Espera 5
  Teclado -Texto $Usuario -Intro -Espera 3
  Teclado -Texto $Clave -Intro -Espera 20
  Teclado -Texto "sudo loadkeys us" -Intro -Espera 4
  Teclado -Texto $Clave -Intro -Espera 6
  Teclado -Texto "{ blaro-robot-check --serie --puerto /dev/ttyS1; r=`$?; sync; echo FIN BLARO-ROBOT `$r; } 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | sudo tee /dev/ttyS0 >/dev/null" -Intro -Espera 5

  while (-not ((Test-Path $serie) -and (Select-String -Path $serie -SimpleMatch "FIN BLARO-ROBOT" -Quiet))) {
    if (((Get-Date) - $t0).TotalSeconds -gt 900) { throw "blaro-robot-check no ha terminado" }
    Start-Sleep 3
  }
  $total = [int]((Get-Date) - $t0).TotalSeconds
  VB controlvm $Vm poweroff | Out-Null
} finally {
  if (-not $arduino.HasExited) { Stop-Process -Id $arduino.Id -Force }
}

$texto = Get-Content $serie -Raw
$res = ([regex]::Match($texto, "Resultado: [^\r\n]*")).Value
$rc = ([regex]::Match($texto, "FIN BLARO-ROBOT (\d+)")).Groups[1].Value
$pong = ([regex]::Match($texto, "ttyS1 responde a PING: [^\r\n]*")).Value
$resumen = @(
  "Prueba del perfil Robot en $Vm ($(Get-Date -Format 'dd/MM/yyyy HH:mm'))",
  "blaro-robot-check --serie --puerto /dev/ttyS1: $res (código $rc)",
  "Arduino simulado: $(if ($pong) { $pong } else { 'SIN RESPUESTA' })",
  "RNF-05 · de encender la VM a ROS 2 comprobado (talker/listener incluido): $total s (objetivo < 300 s)"
)
$resumen | Tee-Object -FilePath (Join-Path $dir "resumen.txt")
if ($rc -ne "0" -or $total -ge 300) { exit 1 }
