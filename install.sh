#!/bin/sh
# Manual installer for OpenWrt (without opkg).
set -eu

install -d /usr/bin /etc
install -m 0755 ./files/ntfy.sh /usr/bin/ntfy
install -m 0600 ./files/ntfy.conf /etc/ntfy.conf

echo "Installed /usr/bin/ntfy and /etc/ntfy.conf"
echo "Edit /etc/ntfy.conf and replace REPLACE_WITH_TOKEN."
