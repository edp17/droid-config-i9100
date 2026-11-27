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
BT_ADDR="/efs/bluetooth/bt_addr"
BT_DEST="/etc/firmware/btmac"

if [ ! -s "$BT_ADDR" ]; then
    echo "Bluetooth MAC address unavailable: $BT_ADDR" >&2
    exit 1
fi

cat "$BT_ADDR" > "${BT_DEST}.tmp" &&
    mv -f "${BT_DEST}.tmp" "$BT_DEST"