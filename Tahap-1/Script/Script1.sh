#!/bin/bash
# Kelompok 5 - Distro Pengembang IoT. Jalankan di terminal chroot Cubic.
set -Eeuo pipefail
export DEBIAN_FRONTEND=noninteractive
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
log() { printf '\n==> %s\n' "$*"; }
stop() { echo "ERROR: $*" >&2; exit 1; }
[ "$(id -u)" -eq 0 ] && [ "$(hostname)" = cubic ] || stop "jalankan sebagai root di chroot Cubic."

log "Langkah 1: repository"
apt update
add-apt-repository -y universe
add-apt-repository -y multiverse
apt update

