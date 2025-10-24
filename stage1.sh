#!/usr/bin/env bash

set -eu

ARCH="x86_64"
VERSION="3.20.3"
MIRROR="https://dl-cdn.alpinelinux.org/alpine"

short_version=$(echo ${VERSION} | sed 's!\.[0-9]*$!!')
iso="alpine-virt-${VERSION}-${ARCH}.iso"
url="${MIRROR}/v${short_version}/releases/${ARCH}/${iso}"

apt -y install wget
wget "${url}"{,.sha256,.asc} "https://alpinelinux.org/keys/ncopa.asc"
sha256sum -c "${iso}.sha256"
gpg --import < ncopa.asc
gpg --verify "${iso}"{.asc,}

mount -t iso9660 "${iso}" /mnt
cp -a /mnt/* /
cp -a /mnt/* /boot/ # in case if you have a separate /boot partition and the rest of stuff on LVM
umount /mnt

echo '#!/bin/sh
cat << EOF
menuentry "Alpine Linux" --unrestricted {
  linux /boot/vmlinuz-virt
  initrd /boot/initramfs-virt
}
EOF' > /etc/grub.d/99_custom

chmod +x /etc/grub.d/99_custom
update-grub2
grub-reboot "Alpine Linux"
reboot
