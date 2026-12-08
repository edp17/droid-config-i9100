#!/bin/sh

set -eu

LOCK=/sys/module/stand_hotplug/parameters/lock
CPU1=/sys/devices/system/cpu/cpu1/online
CPUS=/sys/devices/system/cpu/online

echo "i9100: Preparing CPU configuration for shutdown"

echo 1 > "$LOCK"

sleep 3

if [ "$(cat "$CPU1")" = "0" ]; then
    echo 1 > "$CPU1"
fi

echo "i9100: Hotplug lock: $(cat "$LOCK")"
echo "i9100: Online CPUs: $(cat "$CPUS")"

if [ "$(cat "$CPUS")" != "0-1" ]; then
    echo "i9100: Failed to bring both CPUs online" >&2
    exit 1
fi

echo "i9100: Shutdown preparation complete"
