#!/bin/bash
# Kelompok 5 - Distro Pengembang IoT. Jalankan di terminal chroot Cubic.
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
log() { printf '\n==> %s\n' "$*"; }
stop() { echo "ERROR: $*" >&2; exit 1; }
[ "$(id -u)" -eq 0 ] && [ "$(hostname)" = cubic ] || stop "jalankan sebagai root di chroot Cubic."

log "Langkah 2: XFCE + LightDM"
apt install -y xfce4 xfce4-goodies lightdm lightdm-gtk-greeter \
  xfce4-terminal network-manager-gnome greybird-gtk-theme elementary-xfce-icon-theme
echo "lightdm shared/default-x-display-manager select lightdm" | debconf-set-selections
echo "/usr/sbin/lightdm" > /etc/X11/default-display-manager
dpkg-reconfigure -f noninteractive lightdm

# Hapus hanya paket yang memang terpasang
mapfile -t HAPUS < <(dpkg-query -W -f='${db:Status-Abbrev} ${Package}\n' \
  ubuntu-desktop ubuntu-desktop-minimal gnome-shell gdm3 'libreoffice*' 'rhythmbox*' 'thunderbird*' \
  aisleriot gnome-mahjongg gnome-mines gnome-sudoku 2>/dev/null | awk '$1=="ii"{print $2}')
if [ "${#HAPUS[@]}" -gt 0 ]; then apt purge -y "${HAPUS[@]}"; fi
apt autoremove -y
apt install -y xfce4 lightdm lightdm-gtk-greeter ubiquity ubiquity-frontend-gtk casper
# Pastikan LightDM jadi display manager setelah GDM3 dihapus
echo "/usr/sbin/lightdm" > /etc/X11/default-display-manager
ln -sf /lib/systemd/system/lightdm.service /etc/systemd/system/display-manager.service
