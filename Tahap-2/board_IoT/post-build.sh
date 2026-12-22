#!/bin/sh
set -e
TARGET="$1"
TOKEN=$(cat "$BR2_EXTERNAL_GW_PATH/token.txt")
printf 'Gateway IoT Kelompok 3\nToken: %s\n\n' "$TOKEN" > "$TARGET/etc/issue"
cp "$TARGET/etc/issue" "$TARGET/etc/motd"
W="$TARGET/etc/systemd/system/multi-user.target.wants"
mkdir -p "$W"
for s in mosquitto gw-sensor; do
	ln -sf "/etc/systemd/system/$s.service" "$W/$s.service"
done
