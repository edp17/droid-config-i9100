#!/usr/bin/env bash

#      Copyright (C) 2021 edp17
#
#  This Program is free software; you can redistribute it and/or modify
#  it under the terms of the GNU General Public License as published by
#  the Free Software Foundation; either version 2, or (at your option)
#  any later version.
#
#  This Program is distributed in the hope that it will be useful,
#  but WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
#  GNU General Public License for more details.
#

# Populate real BT MAC address
#!/usr/bin/env bash

set -e

FACTORY_MAC="/efs/bluetooth/bt_addr"
TARGET_MAC="/etc/firmware/btmac"
STORAGE_DIR="/var/lib/droid"
SAVED_MAC="$STORAGE_DIR/btmac"

umask 077

read_valid_mac()
{
    [ -r "$1" ] || return 1

    local mac

    mac="$(LC_ALL=C grep -a -E -x -m 1 \
        '([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}' \
        "$1" | tr 'A-F' 'a-f')"

    case "$mac" in
        ""|00:00:00:00:00:00|ff:ff:ff:ff:ff:ff)
            return 1
            ;;
    esac

    printf '%s\n' "$mac"
}

write_mac()
{
    local path="$1"
    local address="$2"
    local temporary

    temporary="$(mktemp "${path}.XXXXXX")"

    printf '%s\n' "$address" > "$temporary"
    chmod 644 "$temporary"
    mv -f "$temporary" "$path"
}

generate_mac()
{
    local bytes

    bytes="$(od -An -N 5 -t x1 /dev/urandom)"

    set -- $bytes

    [ "$#" -eq 5 ] || return 1

    printf '02:%s:%s:%s:%s:%s\n' \
        "$1" "$2" "$3" "$4" "$5"
}

mkdir -p "$STORAGE_DIR"

if MAC="$(read_valid_mac "$FACTORY_MAC")"; then

    echo "Using factory Bluetooth address"

elif MAC="$(read_valid_mac "$SAVED_MAC")"; then

    echo "Using persistent fallback Bluetooth address"

else

    echo "Factory Bluetooth address missing or invalid"

    MAC="$(generate_mac)"

    write_mac "$SAVED_MAC" "$MAC"

    echo "Generated persistent fallback Bluetooth address"

fi

write_mac "$TARGET_MAC" "$MAC"

echo "Bluetooth address provisioned successfully"