#!/bin/bash
# Kelompok 5 - Distro Pengembang IoT. Jalankan di terminal chroot Cubic.
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
log() { printf '\n==> %s\n' "$*"; }
stop() { echo "ERROR: $*" >&2; exit 1; }
[ "$(id -u)" -eq 0 ] && [ "$(hostname)" = cubic ] || stop "jalankan sebagai root di chroot Cubic."

log "Langkah 3: autologin Live USB"
USER_LIVE="$(sed -n 's/^export USERNAME="\{0,1\}\([^"]*\)"\{0,1\}.*/\1/p' /etc/casper.conf)"
USER_LIVE="${USER_LIVE:-ubuntu}"
[[ "$USER_LIVE" =~ ^[a-z_][a-z0-9_-]*$ ]] ||
  stop "USERNAME '$USER_LIVE' di /etc/casper.conf tidak valid (huruf kecil, tanpa spasi)."
mkdir -p /etc/lightdm/lightdm.conf.d
cat > /etc/lightdm/lightdm.conf.d/50-xfce-default.conf <<EOF
[Seat:*]
user-session=xfce
greeter-session=lightdm-gtk-greeter
EOF
cat > /etc/lightdm/lightdm.conf.d/50-live-autologin.conf <<EOF
[Seat:*]
autologin-guest=false
autologin-user=$USER_LIVE
autologin-user-timeout=0
autologin-session=xfce
EOF
