<#
  probar-ventoy.ps1 · Prueba la persistencia del USB con Ventoy en VirtualBox (requisito del USB vivo).

  Parte del "pincho" virtual que crea tools/probar-ventoy.sh (Ventoy + ISO + persistencia):
  1. Lo convierte en un disco de VirtualBox y arranca una VM UEFI desde él.
  2. En el menú de Ventoy elige la ISO; en el de Blaro-UDIT, «…guardando los cambios».
  3. En la sesión en vivo escribe un fichero en el directorio personal y otro en /etc (la parte
     del sistema), y vuelca al puerto serie qué capa de
     escritura usa el sistema (debe ser el fichero casper-rw del pincho).
  4. Reinicia, vuelve a entrar con persistencia y comprueba que el fichero sigue ahí.

  Uso:
    wsl -d Ubuntu -u root -- tools/probar-ventoy.sh out/blaro-udit-X-aula-amd64.iso /var/tmp/ventoy-prueba.img
    tools\probar-ventoy.ps1 -Img \\wsl.localhost\Ubuntu\var\tmp\ventoy-prueba.img
  Resultado: out\ventoy-<nombre>\ (capturas y serie.txt, que acaba en «PERSISTENCIA: OK» o «FALLO»)
#>
param(
  [Parameter(Mandatory = $true)][string]$Img,
  [string]$Nombre = "Blaro-UDIT-ventoy",
  [string]$Salida = "",
  [switch]$Ventana   # VM en ventana visible (ver probar-instalacion.ps1)
)
$ErrorActionPreference = "Stop"
$vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$aqui = Split-Path $MyInvocation.MyCommand.Path
if (-not $Salida) { $Salida = Join-Path (Split-Path $aqui) "out" }
$dir = Join-Path $Salida "ventoy-$Nombre"
New-Item -ItemType Directory -Force $dir | Out-Null
$serie = Join-Path $dir "serie.txt"
function VB { $ErrorActionPreference = "Continue"; (& $vbox @args 2>&1 | ForEach-Object { "$_" }) -join "`n" }
function Teclado { param([string]$Texto = "", [switch]$Intro, [int]$Tty = 0, [string]$Tecla = "", [int]$Espera = 2)
  $a = @{ Vm = $Nombre; Espera = $Espera }
  if ($Texto) { $a.Texto = $Texto }; if ($Intro) { $a.Intro = $true }; if ($Tty) { $a.Tty = $Tty }; if ($Tecla) { $a.Tecla = $Tecla }
  & (Join-Path $aqui "vm-teclado.ps1") @a }
function Captura([string]$fichero) { $f = Join-Path $dir $fichero; VB controlvm $Nombre screenshotpng $f | Out-Null; $f }
function Paso([string]$t) { Write-Host ("[{0:HH:mm:ss}] {1}" -f (Get-Date), $t) -ForegroundColor Yellow }
function EsperaSerie([string]$texto, [int]$max) {
  $ini = Get-Date
  while (((Get-Date) - $ini).TotalSeconds -lt $max) {
    Start-Sleep 10
    if ((Test-Path $serie) -and (Select-String -Path $serie -SimpleMatch $texto -Quiet)) { return }
  }
  throw "No ha aparecido «$texto» en el puerto serie en $max s"
}
# Espera al escritorio de la sesión en vivo (captura de más de 150 KB, como en probar-instalacion.ps1)
function EsperaEscritorio([int]$max, [string]$prefijo) {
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
  throw "No ha llegado al escritorio en $max s"
}
# Del encendido al escritorio: menú de Ventoy → menú de Blaro-UDIT → entrada con persistencia
function ArrancaConPersistencia([string]$prefijo) {
  Start-Sleep 25; Captura "$prefijo-a-menu-ventoy.png" | Out-Null
  Teclado -Intro -Espera 20                    # la única ISO del pincho
  Captura "$prefijo-b-menu-blaro.png" | Out-Null
  Teclado -Tecla abajo -Espera 2               # 2.ª entrada: «…guardando los cambios»
  Captura "$prefijo-c-elegida.png" | Out-Null
  Teclado -Intro -Espera 5
  $t = EsperaEscritorio 900 "$prefijo-d-arranque"
  Paso "   Escritorio a los ~$t s"
  # Consola tty2 con el usuario en vivo (sin contraseña) y teclado de EE. UU. (el de VirtualBox)
  Start-Sleep 30
  Teclado -Tty 2 -Espera 5
  Teclado -Texto "blaro" -Intro -Espera 15
  Teclado -Texto "sudo loadkeys us" -Intro -Espera 4
}

# ---------------------------------------------------------------- 0. disco de VirtualBox
$vdi = Join-Path ([Environment]::GetFolderPath("UserProfile")) "VirtualBox VMs\$Nombre.vdi"
if ((VB list vms) -match [regex]::Escape("`"$Nombre`"")) {
  VB controlvm $Nombre poweroff | Out-Null; Start-Sleep 2; VB unregistervm $Nombre --delete | Out-Null
}
VB closemedium disk $vdi --delete | Out-Null
if (Test-Path $vdi) { Remove-Item $vdi }
Paso "0/3 Convirtiendo el pincho virtual en disco de VirtualBox"
VB convertfromraw $Img $vdi --format VDI | Out-Null
if (-not (Test-Path $vdi)) { throw "No se ha podido convertir $Img" }

VB createvm --name $Nombre --ostype Ubuntu_64 --register | Out-Null
VB modifyvm $Nombre --memory 4096 --cpus 2 --firmware efi --graphicscontroller vmsvga --vram 64 `
  --audio-driver none --nic1 nat --boot1 disk --boot2 none --rtc-use-utc on --mouse usbtablet `
  --paravirtprovider kvm --uart1 0x3F8 4 --uartmode1 file $serie | Out-Null
# El pincho va como disco USB: así lo ve el firmware y así lo ve casper
# El pincho va como disco SATA: el firmware EFI de VirtualBox no arranca desde su almacenamiento USB
# emulado («No bootable option or device was found», 13/12). Para Ventoy y la persistencia da igual
# el bus: el contenido del disco es el mismo que el del pincho de verdad.
VB storagectl $Nombre --name SATA --add sata --controller IntelAhci --portcount 1 --hostiocache on | Out-Null
VB storageattach $Nombre --storagectl SATA --port 0 --device 0 --type hdd --medium $vdi | Out-Null

# ---------------------------------------------------------------- 1. primer arranque: escribir
Paso "1/3 Primer arranque con persistencia"
VB startvm $Nombre --type $(if ($Ventana) { "gui" } else { "headless" }) | Out-Null
ArrancaConPersistencia "1"
Teclado -Texto "export SYSTEMD_PAGER=cat; M=prueba-`$(date +%s); echo `$M > ~/persistencia.txt; echo `$M | sudo tee /etc/blaro-persistencia >/dev/null; { echo ===== PRIMER ARRANQUE; cat /proc/cmdline; echo escrito: `$M; findmnt -n -o SOURCE,FSTYPE,OPTIONS /; mount | grep -E 'casper-rw|cow' ; cat /etc/blaro-persistencia; echo PRIMER-ARRANQUE-FIN; } 2>&1 | sudo tee /dev/ttyS0 >/dev/null; sync" -Intro -Espera 5
EsperaSerie "PRIMER-ARRANQUE-FIN" 300
Captura "1-e-escrito.png" | Out-Null

# ---------------------------------------------------------------- 2. reinicio
Paso "2/3 Apagando y volviendo a encender"
# Apagado completo y encendido, como quitar el pincho y volver a ponerlo. Con «sudo reboot»
# (reinicio en caliente) Ventoy 1.1.18 en el EFI de VirtualBox no volvía a cargar la ISO
# («error: cannot load image», 13/12); en frío arranca bien
Teclado -Texto "sudo poweroff" -Intro -Espera 5
for ($k = 0; $k -lt 90; $k++) {
  if ((VB showvminfo $Nombre --machinereadable) -match 'VMState="poweroff"') { break }
  Start-Sleep 2
}
Start-Sleep 5
VB startvm $Nombre --type $(if ($Ventana) { "gui" } else { "headless" }) | Out-Null
ArrancaConPersistencia "2"

# ---------------------------------------------------------------- 3. segundo arranque: leer
Paso "3/3 Comprobando que el fichero y el programa siguen ahí"
Teclado -Texto "{ echo ===== SEGUNDO ARRANQUE; cat /proc/cmdline; echo leido: `$(cat ~/persistencia.txt 2>&1); echo sistema: `$(cat /etc/blaro-persistencia 2>&1); echo SEGUNDO-ARRANQUE-FIN; } 2>&1 | sudo tee /dev/ttyS0 >/dev/null" -Intro -Espera 5
EsperaSerie "SEGUNDO-ARRANQUE-FIN" 300
Captura "2-e-leido.png" | Out-Null
VB controlvm $Nombre poweroff | Out-Null

# Veredicto: lo escrito en el primer arranque (en el directorio personal y en /etc) se lee en el segundo
$texto = Get-Content $serie -Raw
$escrito = [regex]::Match($texto, "escrito: (prueba-\d+)").Groups[1].Value
$ok = $escrito -and ($texto -match "leido: $escrito") -and ($texto -match "sistema: $escrito")
$veredicto = if ($ok) { "PERSISTENCIA: OK ($escrito)" } else { "PERSISTENCIA: FALLO (mira $serie)" }
Add-Content $serie "`n$veredicto"
Paso $veredicto
if (-not $ok) { exit 1 }
