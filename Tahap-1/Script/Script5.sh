#!/bin/bash
# Kelompok 5 - Distro Pengembang IoT. Jalankan di terminal chroot Cubic.
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
log() { printf '\n==> %s\n' "$*"; }
stop() { echo "ERROR: $*" >&2; exit 1; }
[ "$(id -u)" -eq 0 ] && [ "$(hostname)" = cubic ] || stop "jalankan sebagai root di chroot Cubic."

log "Pembersihan: bersihkan cache"
apt-mark manual xfce4 lightdm lightdm-gtk-greeter ubiquity ubiquity-frontend-gtk casper
apt autoremove -y
apt clean
rm -rf /tmp/* /var/lib/apt/lists/*
log "SELESAI. Klik Next di Cubic, pilih kernel dari /boot."
