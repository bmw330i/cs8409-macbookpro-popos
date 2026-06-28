# Runbook: CS8409 audio on MacBookPro14,1 — Pop!_OS 24.04 (kernel 7.0.x)

Verified procedure used to take a MacBookPro14,1 from **no sound** to working speakers
and headphones, with DKMS so the fix persists across kernel updates.

## 1. Identify hardware
```bash
cat /sys/class/dmi/id/product_name        # MacBookPro14,1
dmesg | grep -iE "cs8409|cirrus"          # CS8409 / CS42L83
```

## 2. Dependencies
```bash
sudo apt install -y gcc linux-headers-generic make patch wget dkms
```

## 3. Build + install
```bash
sudo ./scripts/install.sh
```
The upstream installer expects `/usr/src/linux-source-<ver>.tar.bz2`. A stock
kernel.org `linux-<ver>.tar.xz` works if placed/renamed accordingly; the script copies
it to the expected path. The build outputs `snd-hda-codec-cs8409.ko`.

## 4. Known issue: DKMS PRE_BUILD on kernel 7.0
Tarballs from kernel.org unpack as `linux-<ver>/`, but the installer extracts
`linux-source-<ver>/sound/hda`, so DKMS PRE_BUILD fails and `build/hda` is empty.
Fix used: drop PRE_BUILD and build from the prepared `build/hda` tree:
```ini
# dkms.conf.example — PRE_BUILD removed, version pinned to 0.1
PACKAGE_VERSION="0.1"
BUILT_MODULE_LOCATION[0]="build/hda/codecs/cirrus"
DEST_MODULE_LOCATION[0]="/updates/codecs/cirrus"
AUTOINSTALL="yes"
```
Then:
```bash
sudo ln -sfn $PWD /usr/src/snd_hda_macbookpro-0.1
sudo dkms install -c dkms.conf --force -m snd_hda_macbookpro/0.1
dkms status snd_hda_macbookpro
```

## 5. Verify
```bash
modinfo -n snd_hda_codec_cs8409           # updates/dkms/...ko.zst
cat /sys/module/snd_hda_codec_cs8409/srcversion
aplay -l; pactl get-default-sink
paplay /usr/share/sounds/alsa/Front_Center.wav
```
Set default sink to **Analog Stereo Output**.

## 6. Optional: stop the OS talking on boot
```bash
gsettings set org.gnome.desktop.a11y.applications screen-reader-enabled false
systemctl --user mask speech-dispatcher.service
# system-wide: set DisableAutoSpawn in /etc/speech-dispatcher/speechd.conf
```

## Rollback
```bash
sudo dkms remove snd_hda_macbookpro/0.1 --all
sudo rm -f /lib/modules/$(uname -r)/updates/dkms/snd-hda-codec-cs8409.ko.zst
sudo depmod -a && sudo reboot
```
