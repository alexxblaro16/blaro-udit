<#
  vm-teclado.ps1 · Escribe órdenes en una máquina virtual de VirtualBox y saca una captura.
  Sirve para automatizar pruebas sin Guest Additions (por ejemplo, ejecutar
  systemd-analyze en una consola y volcar la salida al puerto serie).

  Uso:
    tools\vm-teclado.ps1 -Vm Blaro-UDIT-prueba-efi -Tty 2                 # pasa a la consola tty2
    tools\vm-teclado.ps1 -Vm ... -Texto "blaro" -Intro                     # escribe y pulsa Intro
    tools\vm-teclado.ps1 -Vm ... -Texto "systemd-analyze > /dev/ttyS0" -Intro -Captura out\a.png
#>
param(
  [Parameter(Mandatory = $true)][string]$Vm,
  [string]$Texto = "",
  [switch]$Intro,
  [int]$Tty = 0,
  [string]$Captura = "",
  [ValidateSet("", "abajo", "arriba", "esc")][string]$Tecla = "",
  [int]$Veces = 1,
  [int]$Espera = 1
)
$ErrorActionPreference = "Continue"
$vb = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
function Teclas([string[]]$codigos) { & $vb controlvm $Vm keyboardputscancode @codigos 2>&1 | Out-Null }

if ($Tty -gt 0) {
  # Ctrl + Alt + F<n>  (F1 = 3b ... F6 = 40)
  $f = "{0:x2}" -f (0x3a + $Tty)
  $fr = "{0:x2}" -f (0xba + $Tty)
  Teclas @("1d", "38", $f, $fr, "b8", "9d")
  Start-Sleep 2
}
# Teclas especiales (menús de Ventoy y GRUB): flechas con prefijo e0, Esc = 01
$especiales = @{ abajo = @("e0", "50", "e0", "d0"); arriba = @("e0", "48", "e0", "c8"); esc = @("01", "81") }
if ($Tecla) { for ($i = 0; $i -lt $Veces; $i++) { Teclas $especiales[$Tecla]; Start-Sleep -Milliseconds 300 } }
if ($Texto) {
  & $vb controlvm $Vm keyboardputstring $Texto 2>&1 | Out-Null
}
if ($Intro) { Teclas @("1c", "9c") }
Start-Sleep $Espera
if ($Captura) { & $vb controlvm $Vm screenshotpng $Captura 2>&1 | Out-Null }
