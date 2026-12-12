<#
  probar-vm.ps1 · Prueba una ISO de Blaro-UDIT en VirtualBox (Windows) y guarda capturas.

  Crea (o recrea) una máquina virtual con la ISO, la arranca sin ventana y hace una
  captura de pantalla cada N segundos: así quedan registrados el menú de GRUB, la
  animación de Plymouth y el inicio de sesión (criterio RF-05) para el informe.

  Uso:
    tools\probar-vm.ps1 -Iso out\blaro-udit-0.2.0-aula-amd64.iso -Firmware efi
    tools\probar-vm.ps1 -Iso ... -Firmware bios -Segundos 240 -Intervalo 5
    tools\probar-vm.ps1 -Iso ... -Disco 40     # con un disco de 40 GB para probar la instalación
    tools\probar-vm.ps1 -Nombre Kali -Iso kali.iso   # la misma VM para medir Kali
#>
param(
  [Parameter(Mandatory = $true)][string]$Iso,
  [ValidateSet("efi", "bios")][string]$Firmware = "efi",
  [string]$Nombre = "",
  [int]$MemoriaMB = 4096,
  [int]$Cpus = 2,
  [int]$Disco = 0,
  [int]$Segundos = 180,
  [int]$Intervalo = 4,
  [string]$Capturas = "",
  [switch]$Ventana,
  [switch]$NoApagar,
  [string]$Serie = ""    # fichero donde volcar el puerto serie COM1 (/dev/ttyS0)
)
$ErrorActionPreference = "Stop"
$vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
if (-not (Test-Path $vbox)) { throw "No se encuentra VirtualBox en $vbox" }
$Iso = (Resolve-Path $Iso).Path
if (-not $Nombre) { $Nombre = "Blaro-UDIT-prueba-$Firmware" }
if (-not $Capturas) { $Capturas = Join-Path (Split-Path $Iso) "capturas-$Nombre" }
New-Item -ItemType Directory -Force $Capturas | Out-Null

# PowerShell 5 convierte cualquier línea de stderr de un programa en error: aquí se ignora
function VB { $ErrorActionPreference = "Continue"; (& $vbox @args 2>&1 | ForEach-Object { "$_" }) -join "`n" }

# Si ya existe, se apaga y se borra (con su disco)
if ((VB list vms) -match [regex]::Escape("`"$Nombre`"")) {
  VB controlvm $Nombre poweroff | Out-Null
  Start-Sleep 2
  VB unregistervm $Nombre --delete | Out-Null
}

VB createvm --name $Nombre --ostype Ubuntu_64 --register | Out-Null
VB modifyvm $Nombre --memory $MemoriaMB --cpus $Cpus --firmware $Firmware `
  --graphicscontroller vmsvga --vram 64 --audio-driver none --nic1 nat `
  --boot1 dvd --boot2 disk --boot3 none --rtc-use-utc on --mouse usbtablet `
  --paravirtprovider kvm | Out-Null
# Con Hyper-V activo (WSL2, Docker), VirtualBox va en modo NEM y la VM se congelaba con
# mucho trabajo de disco (dpkg, unsquashfs): reloj paravirtualizado KVM y caché del anfitrión
if ($Serie) {
  if (-not [IO.Path]::IsPathRooted($Serie)) { $Serie = Join-Path (Get-Location).Path $Serie }
  if (Test-Path $Serie) { Remove-Item $Serie }
  VB modifyvm $Nombre --uart1 0x3F8 4 --uartmode1 file $Serie | Out-Null
}
VB storagectl $Nombre --name SATA --add sata --controller IntelAhci --portcount 2 --hostiocache on | Out-Null
VB storageattach $Nombre --storagectl SATA --port 0 --device 0 --type dvddrive --medium $Iso | Out-Null
if ($Disco -gt 0) {
  $vdi = Join-Path ([Environment]::GetFolderPath("UserProfile")) "VirtualBox VMs\$Nombre\$Nombre.vdi"
  VB createmedium disk --filename $vdi --size ($Disco * 1024) | Out-Null
  VB storageattach $Nombre --storagectl SATA --port 1 --device 0 --type hdd --medium $vdi | Out-Null
}

$tipo = if ($Ventana) { "gui" } else { "headless" }
Write-Host ">> Arrancando $Nombre ($Firmware, $MemoriaMB MB) con $(Split-Path $Iso -Leaf)"
VB startvm $Nombre --type $tipo | Out-Null

$inicio = Get-Date
$n = 0
while (((Get-Date) - $inicio).TotalSeconds -lt $Segundos) {
  Start-Sleep $Intervalo
  $t = [int]((Get-Date) - $inicio).TotalSeconds
  $f = Join-Path $Capturas ("{0:D3}s.png" -f $t)
  VB controlvm $Nombre screenshotpng $f | Out-Null
  $n++
}
Write-Host ">> $n capturas en $Capturas"
if (-not $NoApagar) { VB controlvm $Nombre poweroff | Out-Null; Write-Host ">> Máquina apagada" }
