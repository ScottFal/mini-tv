#!/bin/bash
# Builds files-zero2w/usr/local/bin/pitv-bluealsa: Debian's bluez-alsa 4.3.1-3 (the version on the TV) + bluealsa-resync.patch
#   docker run --rm --platform linux/arm64 -v <this folder>:/w debian:trixie bash /w/build-bluealsa.sh
set -ex
VER=4.3.1-3
echo 'deb-src http://deb.debian.org/debian trixie main' > /etc/apt/sources.list.d/src.list
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends dpkg-dev >/dev/null
DEBIAN_FRONTEND=noninteractive apt-get build-dep -y -qq --no-install-recommends bluez-alsa=$VER >/dev/null
cd /root && apt-get source -q bluez-alsa=$VER && cd bluez-alsa-*/
patch -p1 < /w/bluealsa-resync.patch
DEB_BUILD_OPTIONS="nocheck parallel=$(nproc)" dpkg-buildpackage -b -uc -us >/w/bluealsa-build.log 2>&1
B=$(find debian -path '*/usr/bin/bluealsa' -type f | head -1)
strip -o /w/pitv-bluealsa "$B"  # then move it to files-zero2w/usr/local/bin/
ls -l /w/pitv-bluealsa; ldd /w/pitv-bluealsa; /w/pitv-bluealsa --version
