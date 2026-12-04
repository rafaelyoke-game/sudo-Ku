#!/bin/bash
# Kelompok 5 - Distro Pengembang IoT. Jalankan di terminal chroot Cubic.
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
log() { printf '\n==> %s\n' "$*"; }
stop() { echo "ERROR: $*" >&2; exit 1; }
[ "$(id -u)" -eq 0 ] && [ "$(hostname)" = cubic ] || stop "jalankan sebagai root di chroot Cubic."
ASET="$DIR/../Asset"
WP_DIR=/usr/share/backgrounds/distro-custom
WP=$WP_DIR/wallpaper-distro.jpg
[ -f "$ASET/wallpaper-distro.jpg" ] || stop "wallpaper-distro.jpg belum ada di Asset."

log "Langkah 4: wallpaper"
install -d -m 755 "$WP_DIR"
install -m 644 "$ASET/wallpaper-distro.jpg" "$WP"
mkdir -p /usr/share/backgrounds/xfce
ln -sf "$WP" /usr/share/backgrounds/xfce/xfce-verticals.png
ln -sf "$WP" /usr/share/backgrounds/xfce/xfce-shapes.svg

XFCONF=/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml
mkdir -p "$XFCONF"
{
  echo '<?xml version="1.0" encoding="UTF-8"?>'
  echo '<channel name="xfce4-desktop" version="1.0">'
  echo ' <property name="backdrop" type="empty">'
  echo '  <property name="screen0" type="empty">'
  for m in monitorVirtual1 monitor0; do
    cat <<EOF
   <property name="$m" type="empty">
    <property name="workspace0" type="empty">
     <property name="last-image" type="string" value="$WP"/>
     <property name="image-style" type="int" value="5"/>
    </property>
   </property>
EOF
  done
  echo '  </property>'
  echo ' </property>'
  echo '</channel>'
} > "$XFCONF/xfce4-desktop.xml"

cat > /etc/lightdm/lightdm-gtk-greeter.conf <<EOF
[greeter]
background=$WP
theme-name=Greybird
icon-theme-name=elementary-xfce-dark
EOF
