# Tahap 2: Gateway IoT (Kelompok 3)

Host Ubuntu 22.04/24.04. Jangan jalankan sebagai root (kecuali apt).

## 1. Persiapan
    sudo apt install build-essential git wget cpio unzip rsync bc file libncurses-dev qemu-system-x86
    cd ~ && wget https://buildroot.org/downloads/buildroot-2025.02.21.tar.xz
    tar xf buildroot-2025.02.21.tar.xz && mv buildroot-2025.02.21 buildroot
Ganti versi jika dosen menetapkan versi LTS lain. Isi token dari dosen di `token.txt`.

## 2. Build
    cd tahap2
    ./scripts/setup.sh
    ./scripts/buat-patch.sh
    . scripts/env.sh && br
    ./run.sh
Build pertama bisa beberapa jam. Commit hasil `configs/`, `patches/`, dan `gw_nr.h`.
Jika token diganti: ulangi `buat-patch.sh`, lalu `br`.

## 3. Uji (login root / root123)
    systemctl status mosquitto gw-sensor
    mosquitto_sub -t gateway/sensor -C 3
    ctxsw_test                 # proses sendiri
    ctxsw_test 1               # systemd
    ctxsw_test 99999           # harus gagal: No such process
    P=$(pidof mosquitto); ctxsw_test $P; grep ctxt /proc/$P/status
SSH dari host: `ssh -p 2222 iot@localhost` (password iot123).

## 4. Konfigurasi kernel dan perbandingan ukuran
    . scripts/env.sh
    br linux-menuconfig        # periksa / matikan fitur
    ls -l $O/images/bzImage
Perubahan menuconfig yang ingin disimpan tulis juga di `board/linux.fragment`, lalu `br linux-dirclean && br`.

Baseline (bawaan, di folder terpisah):

    make -C ~/buildroot O=$HOME/output-base qemu_x86_64_defconfig
    make -C ~/buildroot O=$HOME/output-base
    ls -l ~/output-base/images/bzImage
