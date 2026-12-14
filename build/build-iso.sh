#!/bin/bash
# Construye la ISO de Blaro-UDIT desde cero, sin pasos manuales.
#
#   sudo build/build-iso.sh                 variante «aula» (por defecto)
#   sudo VARIANT=robot build/build-iso.sh   variante «robot» (sin escritorio)
#
# Pasos: 1) paquetes propios  2) Ubuntu mínimo con debootstrap  3) chroot con los
# perfiles  4) squashfs  5) GRUB para BIOS y UEFI (con Secure Boot)  6) ISO híbrida
# con xorriso, compatible con Ventoy, grabación directa en USB y máquinas virtuales.
set -euo pipefail
. "$(dirname "$0")/lib.sh"

requiere_root
requiere debootstrap mksquashfs xorriso grub-mkimage mkfs.vfat mcopy dpkg-deb dpkg-scanpackages rsvg-convert
LISTA="$RAIZ/config/variants/$VARIANT.list"
[ -f "$LISTA" ] || error "no existe la variante $VARIANT ($LISTA)"

NOMBRE_ISO="$DISTRO_ID-$DISTRO_VERSION-$VARIANT-$ARCH.iso"
ETIQUETA="BLARO_UDIT_$(echo "$DISTRO_VERSION" | tr -d .)"
INICIO=$(date +%s)
mkdir -p "$WORK_DIR" "$OUT_DIR"
trap desmontar_chroot EXIT

# --------------------------------------------------------------------------
# DESDE=N reanuda la construcción en el paso N (4: squashfs; 5: GRUB e ISO) reutilizando lo ya hecho
DESDE="${DESDE:-1}"
if [ "$DESDE" -le 3 ]; then
paso "1/6 Paquetes propios ($DISTRO_VERSION)"
rm -rf "$WORK_DIR/debs"
OUT_DIR="$WORK_DIR" "$RAIZ/packages/build.sh" "$WORK_DIR/debs"
(cd "$WORK_DIR/debs" && dpkg-scanpackages --multiversion . /dev/null > Packages 2>/dev/null)

# --------------------------------------------------------------------------
paso "2/6 Ubuntu $BASE_VERSION mínimo con debootstrap"
desmontar_chroot
rm -rf "$CHROOT"
BASE_TAR="$WORK_DIR/cache/debootstrap-$BASE_SUITE-$ARCH.tar"
mkdir -p "$WORK_DIR/cache"
if [ ! -f "$BASE_TAR" ] || [ "${SIN_CACHE:-0}" = 1 ]; then
  info "descargando la base (se guarda en caché para las siguientes construcciones)"
  debootstrap --arch="$ARCH" --variant=minbase --components="$BASE_COMPONENTS" \
    --make-tarball="$BASE_TAR" "$BASE_SUITE" "$WORK_DIR/tmp-tarball" "$BASE_MIRROR"
  rm -rf "$WORK_DIR/tmp-tarball"
fi
debootstrap --arch="$ARCH" --variant=minbase --components="$BASE_COMPONENTS" \
  --unpack-tarball="$BASE_TAR" "$BASE_SUITE" "$CHROOT" "$BASE_MIRROR"

# --------------------------------------------------------------------------
paso "3/6 Configuración dentro del chroot (variante $VARIANT)"
montar_chroot
cp /etc/resolv.conf "$CHROOT/etc/resolv.conf"
# systemd-resolved (dependencia de udit-base) convierte /etc/resolv.conf en un enlace a su fichero
# de /run al instalarse: se deja ese fichero preparado para que el chroot no se quede sin DNS
mkdir -p "$CHROOT/run/systemd/resolve"
cp /etc/resolv.conf "$CHROOT/run/systemd/resolve/stub-resolv.conf"
mkdir -p "$CHROOT/tmp/blaro"
cp -r "$WORK_DIR/debs" "$CHROOT/tmp/blaro/debs"
cp "$LISTA" "$CHROOT/tmp/blaro/paquetes.list"
install -m755 "$RAIZ/build/chroot-setup.sh" "$CHROOT/tmp/blaro/chroot-setup.sh"
en_chroot BASE_MIRROR="$BASE_MIRROR" /tmp/blaro/chroot-setup.sh 2>&1 | tee "$WORK_DIR/chroot.log"
[ "${PIPESTATUS[0]}" -eq 0 ] || error "falló la configuración del chroot (ver $WORK_DIR/chroot.log)"

# Ganchos opcionales (por ejemplo, preinstalar la IA del robot)
for g in "$RAIZ"/build/hooks/*.chroot; do
  [ -f "$g" ] || continue
  info "gancho $(basename "$g")"
  install -m755 "$g" "$CHROOT/tmp/gancho" && en_chroot /tmp/gancho && rm -f "$CHROOT/tmp/gancho"
done

# Manifiesto (lista de paquetes) para el informe y para el instalador
en_chroot dpkg-query -W --showformat='${Package} ${Version}\n' > "$WORK_DIR/filesystem.manifest"
rm -f "$CHROOT/etc/resolv.conf"
ln -sf ../run/systemd/resolve/stub-resolv.conf "$CHROOT/etc/resolv.conf"
desmontar_chroot

# --------------------------------------------------------------------------
fi
if [ "$DESDE" -le 4 ]; then
paso "4/6 Sistema de archivos comprimido (squashfs)"
rm -rf "$IMAGEN"
mkdir -p "$IMAGEN"/{casper,boot/grub,.disk,EFI/boot}
KERNEL="$(ls "$CHROOT"/boot/vmlinuz-* | sort -V | tail -1)"
INITRD="$(ls "$CHROOT"/boot/initrd.img-* | sort -V | tail -1)"
cp "$KERNEL" "$IMAGEN/casper/vmlinuz"
cp "$INITRD" "$IMAGEN/casper/initrd"
cp "$WORK_DIR/filesystem.manifest" "$IMAGEN/casper/filesystem.manifest"
mksquashfs "$CHROOT" "$IMAGEN/casper/filesystem.squashfs" \
  -comp "${COMPRESION:-xz}" -b 1M -noappend -wildcards \
  -e 'boot/initrd*' -e 'proc/*' -e 'sys/*' -e 'dev/*' -e 'run/*' -e 'tmp/*'
printf '%s' "$(du -sx --block-size=1 "$CHROOT" | cut -f1)" > "$IMAGEN/casper/filesystem.size"

# Datos del medio (casper y el GRUB firmado buscan /.disk/info)
echo "$DISTRO_NAME $DISTRO_VERSION \"$DISTRO_CODENAME\" - $VARIANT $ARCH ($(date -u +%Y%m%d))" > "$IMAGEN/.disk/info"
echo "full_cd/single" > "$IMAGEN/.disk/cd_type"
echo "$DISTRO_URL" > "$IMAGEN/.disk/release_notes_url"
touch "$IMAGEN/.disk/base_installable"

# --------------------------------------------------------------------------
fi
paso "5/6 Menú de arranque (GRUB) con el tema de UDIT y ROBITA-LAB"
rm -rf "${IMAGEN:?}/boot" "${IMAGEN:?}/EFI"; mkdir -p "$IMAGEN/boot/grub" "$IMAGEN/EFI/boot"
TEMA_ORIGEN="$CHROOT/usr/share/grub/themes/blaro-udit"
mkdir -p "$IMAGEN/boot/grub/themes" "$IMAGEN/boot/grub/fonts"
cp -r "$TEMA_ORIGEN" "$IMAGEN/boot/grub/themes/blaro-udit"
cp "$TEMA_ORIGEN"/*.pf2 "$IMAGEN/boot/grub/fonts/"
cp "$CHROOT/usr/share/grub/unicode.pf2" "$IMAGEN/boot/grub/fonts/" 2>/dev/null || true
sed -e "s/@NOMBRE@/$DISTRO_NAME/g" -e "s/@VERSION@/$DISTRO_VERSION/g" \
  "$RAIZ/build/grub-live.cfg" > "$IMAGEN/boot/grub/grub.cfg"
if [ "$VARIANT" = robot ]; then
  # La variante robot arranca por defecto sin escritorio
  sed -i 's/^set default=.*/set default=robot/' "$IMAGEN/boot/grub/grub.cfg"
fi
# El GRUB firmado de Ubuntu lee también EFI/ubuntu/grub.cfg en algunos firmwares
mkdir -p "$IMAGEN/EFI/ubuntu"
printf 'search --set=root --file /.disk/info\nset prefix=($root)/boot/grub\nconfigfile $prefix/grub.cfg\n' > "$IMAGEN/EFI/ubuntu/grub.cfg"

# UEFI con Secure Boot: shim firmado por Microsoft + GRUB firmado por Canonical
# (shimx64.efi.signed es un enlace con ruta absoluta: fuera del chroot apunta al anfitrión)
SHIM=""
for s in shimx64.efi.signed.latest shimx64.efi.signed.previous shimx64.efi; do
  [ -f "$CHROOT/usr/lib/shim/$s" ] && [ ! -L "$CHROOT/usr/lib/shim/$s" ] && { SHIM="$CHROOT/usr/lib/shim/$s"; break; }
done
[ -n "$SHIM" ] || error "no se encuentra el shim firmado en el chroot"
GRUBEFI="$CHROOT/usr/lib/grub/x86_64-efi-signed/gcdx64.efi.signed"
[ -f "$GRUBEFI" ] || GRUBEFI="$CHROOT/usr/lib/grub/x86_64-efi-signed/grubx64.efi.signed"
cp "$SHIM" "$IMAGEN/EFI/boot/bootx64.efi"
cp "$GRUBEFI" "$IMAGEN/EFI/boot/grubx64.efi"
cp "$CHROOT/usr/lib/shim/mmx64.efi" "$IMAGEN/EFI/boot/mmx64.efi" 2>/dev/null || true
# Partición EFI (FAT) que se añade a la ISO
EFIIMG="$WORK_DIR/efiboot.img"
rm -f "$EFIIMG"
mkfs.vfat -C -n BLARO_EFI "$EFIIMG" 10240 >/dev/null
mmd -i "$EFIIMG" ::/EFI ::/EFI/boot ::/EFI/ubuntu
mcopy -i "$EFIIMG" "$IMAGEN"/EFI/boot/* ::/EFI/boot/
mcopy -i "$EFIIMG" "$IMAGEN/EFI/ubuntu/grub.cfg" ::/EFI/ubuntu/

# BIOS (equipos antiguos y algunas máquinas virtuales)
mkdir -p "$IMAGEN/boot/grub/i386-pc"
cp "$CHROOT"/usr/lib/grub/i386-pc/*.mod "$CHROOT"/usr/lib/grub/i386-pc/*.lst "$IMAGEN/boot/grub/i386-pc/"
grub-mkimage -d "$CHROOT/usr/lib/grub/i386-pc" -O i386-pc -o "$WORK_DIR/core.img" \
  -p /boot/grub biosdisk iso9660 part_msdos part_gpt search normal configfile linux \
  all_video gfxterm png font echo test ls
cat "$CHROOT/usr/lib/grub/i386-pc/cdboot.img" "$WORK_DIR/core.img" > "$IMAGEN/boot/grub/i386-pc/eltorito.img"

# Sumas de comprobación de los ficheros de la imagen
(cd "$IMAGEN" && find . -type f ! -name md5sum.txt ! -path './boot/grub/i386-pc/*' -print0 | xargs -0 md5sum > md5sum.txt)

# --------------------------------------------------------------------------
paso "6/6 ISO híbrida (USB, Ventoy, DVD, máquina virtual)"
rm -f "$OUT_DIR/$NOMBRE_ISO"
xorriso -as mkisofs -r -V "$ETIQUETA" -o "$OUT_DIR/$NOMBRE_ISO" \
  -J -joliet-long -l -iso-level 3 \
  -partition_offset 16 \
  --grub2-mbr "$CHROOT/usr/lib/grub/i386-pc/boot_hybrid.img" --mbr-force-bootable \
  -append_partition 2 0xEF "$EFIIMG" -appended_part_as_gpt \
  -c /boot.catalog \
  -b /boot/grub/i386-pc/eltorito.img -no-emul-boot -boot-load-size 4 -boot-info-table --grub2-boot-info \
  -eltorito-alt-boot -e '--interval:appended_partition_2:all::' -no-emul-boot \
  "$IMAGEN" 2>&1 | grep -v '^xorriso : UPDATE' || true
[ -f "$OUT_DIR/$NOMBRE_ISO" ] || error "xorriso no generó la ISO"

(cd "$OUT_DIR" && sha256sum "$NOMBRE_ISO" > "$NOMBRE_ISO.sha256")
cp "$WORK_DIR/filesystem.manifest" "$OUT_DIR/$NOMBRE_ISO.manifest"

FIN=$(date +%s)
paso "Hecho en $(( (FIN-INICIO)/60 )) min $(( (FIN-INICIO)%60 )) s"
info "ISO:    $OUT_DIR/$NOMBRE_ISO ($(du -h "$OUT_DIR/$NOMBRE_ISO" | cut -f1))"
info "SHA256: $(cut -d' ' -f1 "$OUT_DIR/$NOMBRE_ISO.sha256")"
