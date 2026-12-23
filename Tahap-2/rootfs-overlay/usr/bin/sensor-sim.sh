#!/bin/sh
while true; do
	r=$(od -An -N2 -tu2 /dev/urandom | tr -d ' ')
	mosquitto_pub -h 127.0.0.1 -t gateway/sensor \
		-m "{\"suhu\":$((24 + r % 10)),\"kelembapan\":$((55 + r % 30))}"
	sleep 5
done
