#!/bin/bash
# Kelompok 5 - Distro Pengembang IoT. Jalankan di terminal chroot Cubic.
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
log() { printf '\n==> %s\n' "$*"; }
stop() { echo "ERROR: $*" >&2; exit 1; }
[ "$(id -u)" -eq 0 ] && [ "$(hostname)" = cubic ] || stop "jalankan sebagai root di chroot Cubic."
NAMA_DISTRO="Distro Pengembang IoT"
ZONA_WAKTU="Asia/Makassar"
mapfile -t PAKET < <(sed 's/#.*//' "$DIR/../package.txt" | awk 'NF{print $1}')
[ "${#PAKET[@]}" -ge 10 ] || stop "package.txt minimal 10 paket."

log "Langkah 6: paket, branding, lokalisasi, first-login"
apt install -y "${PAKET[@]}"
# Selesaikan paket yang belum terkonfigurasi (lihat Troubleshooting no. 2)
dpkg --configure -a
apt -f install -y

sed -i --follow-symlinks \
  -e "s|^PRETTY_NAME=.*|PRETTY_NAME=\"$NAMA_DISTRO\"|" \
  -e "s|^NAME=.*|NAME=\"$NAMA_DISTRO\"|" /etc/os-release
sed -i "s|^DISTRIB_DESCRIPTION=.*|DISTRIB_DESCRIPTION=\"$NAMA_DISTRO\"|" /etc/lsb-release

ln -sf "/usr/share/zoneinfo/$ZONA_WAKTU" /etc/localtime
echo "$ZONA_WAKTU" > /etc/timezone
locale-gen en_US.UTF-8 id_ID.UTF-8
update-locale LANG=en_US.UTF-8

mkdir -p /usr/local/bin /etc/skel/.config/autostart
cat > /usr/local/bin/first-login.sh <<EOF
#!/bin/bash
FLAG="\$HOME/.first_login_done"
if [ ! -f "\$FLAG" ]; then
  touch "\$FLAG"
  xfce4-terminal --hold -e "bash -c 'echo Selamat datang di $NAMA_DISTRO; uname -a; echo Konfigurasi awal berhasil dijalankan.'"
fi
EOF
chmod 755 /usr/local/bin/first-login.sh
cat > /etc/skel/.config/autostart/first-login.desktop <<EOF
[Desktop Entry]
Type=Application
Name=First Login Setup
Exec=/usr/local/bin/first-login.sh
X-GNOME-Autostart-enabled=true
EOF
