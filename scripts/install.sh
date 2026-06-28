#!/usr/bin/env bash
# Install/persist the patched Cirrus CS8409 audio driver via DKMS.
# Tested on MacBookPro14,1 / Pop!_OS 24.04 (kernel 7.0.x). See docs/RUNBOOK.md.
# License: GPL-2.0. Driver (c) davidjo / oliveira11670; install help leifliddy.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then echo "Run with sudo." >&2; exit 1; fi

UP="https://codeberg.org/oliveira11670/snd_hda_macbookpro"
SRC="/usr/local/src/snd_hda_macbookpro"

echo "[*] Installing build deps..."
apt-get install -y gcc linux-headers-generic make patch wget dkms

echo "[*] Fetching upstream driver into ${SRC}..."
[[ -d "$SRC/.git" ]] || git clone "$UP" "$SRC"
cd "$SRC"

echo "[*] Building + installing module (upstream installer)..."
bash install.cirrus.driver.sh

echo "[*] Registering with DKMS (PRE_BUILD removed; build from build/hda)..."
sed -i 's/^PACKAGE_VERSION=.*/PACKAGE_VERSION="0.1"/' dkms.conf
sed -i '/^PRE_BUILD=/d' dkms.conf
dkms remove snd_hda_macbookpro/0.1 --all 2>/dev/null || true
ln -sfn "$SRC" /usr/src/snd_hda_macbookpro-0.1
dkms install -c dkms.conf --force -m snd_hda_macbookpro/0.1
depmod -a

echo "[*] Done. Module:"; modinfo -n snd_hda_codec_cs8409
echo "[*] Reboot, then: paplay /usr/share/sounds/alsa/Front_Center.wav"
