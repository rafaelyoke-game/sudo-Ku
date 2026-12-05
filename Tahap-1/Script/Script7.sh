#!/bin/bash
# Kelompok 5 - Distro Pengembang IoT. Jalankan di terminal chroot Cubic.
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
log() { printf '\n==> %s\n' "$*"; }
stop() { echo "ERROR: $*" >&2; exit 1; }
[ "$(id -u)" -eq 0 ] && [ "$(hostname)" = cubic ] || stop "jalankan sebagai root di chroot Cubic."
mapfile -t PAKET < <(sed 's/#.*//' "$DIR/../package.txt" | awk 'NF{print $1}')

log "Verifikasi"
[ "$(cat /etc/X11/default-display-manager)" = /usr/sbin/lightdm ] || stop "default-display-manager salah."
[[ "$(readlink -f /etc/systemd/system/display-manager.service)" = */lightdm.service ]] || stop "symlink display manager salah."
cat /etc/X11/default-display-manager
ls -l /etc/systemd/system/display-manager.service
update-alternatives --display default.plymouth
dpkg -s "${PAKET[@]}" ubiquity casper >/dev/null && echo "Semua paket terpasang."
ls -l /boot/vmlinuz-* /boot/initrd.img-*
