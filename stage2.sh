#!/usr/bin/env sh

set -eu

DISK="vda"

cp -r /.modloop /root/

setup-interfaces
setup-dns 9.9.9.9
/etc/init.d/networking restart
setup-apkrepos -1
apk add sgdisk
/etc/init.d/networking stop

sgdisk --zap-all "/dev/${DISK}"
setup-alpine
