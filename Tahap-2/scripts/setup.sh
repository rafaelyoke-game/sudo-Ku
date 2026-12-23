#!/bin/bash
# Membuat .config: dari defconfig kelompok, atau dari bawaan QEMU + fragmen
set -e
. "$(dirname "$0")/env.sh"
if [ -f "$GW/configs/gw_kel3_defconfig" ]; then
	br gw_kel3_defconfig
	exit 0
fi
br qemu_x86_64_defconfig
old=$(sed -n 's/^BR2_GLOBAL_PATCH_DIR="\(.*\)"/\1/p' "$O/.config")
frag=$(mktemp)
cp "$GW/board/buildroot.fragment" "$frag"
echo "BR2_GLOBAL_PATCH_DIR=\"$old \$(BR2_EXTERNAL_GW_PATH)/patches\"" >> "$frag"
(cd "$BR" && support/kconfig/merge_config.sh -m -O "$O" "$O/.config" "$frag")
br olddefconfig
br savedefconfig BR2_DEFCONFIG="$GW/configs/gw_kel3_defconfig"
rm "$frag"
