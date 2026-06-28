# Fix No Sound on Intel MacBook Pro (Cirrus CS8409) — Pop!_OS / Ubuntu 24.04 + DKMS

**Get speakers and headphones working on an Intel MacBook Pro running Linux**, using a
patched `snd-hda-codec-cs8409` driver packaged for **DKMS** so it survives kernel
updates. Verified on a **MacBookPro14,1** running **Pop!_OS 24.04 (kernel 7.0.x)**.

> If you bought an Intel MacBook Pro (2016–2017) and installed Linux only to discover
> the speakers are silent, this repo is for you. The internal audio uses an Apple
> **Cirrus Logic CS8409 / CS42L83** codec that mainline Linux does not drive. A
> community out-of-tree driver fixes it; this repo makes installing and **persisting**
> it across kernel upgrades straightforward.

Keywords: MacBook Pro no sound Linux, CS8409, CS42L83, snd-hda-codec-cs8409,
MacBookPro14,1 / 14,2 / 14,3, Ubuntu 24.04 audio fix, Pop!_OS speakers not working,
DKMS, Cirrus codec, Apple T1 audio.

---

## Does this apply to me?

Run this on your Mac:

```bash
lspci -nn | grep -i audio || true
dmesg | grep -iE "cs8409|cirrus" || true
cat /sys/class/dmi/id/product_name   # e.g. MacBookPro14,1
```

If you see a **Cirrus CS8409** codec and no working analog output, you're in the right
place. Confirmed hardware in this build:

| Item | Value |
|------|-------|
| Model | MacBookPro14,1 |
| Codec | Cirrus CS8409 + CS42L83 |
| Vendor / Subsystem | `0x10138409` / `0x106b3300` |
| OS | Pop!_OS 24.04 (Ubuntu base) |
| Kernel | 7.0.x (System76) |
| Audio stack | PipeWire + PulseAudio shim |

---

## Quick start

```bash
sudo apt install -y gcc linux-headers-generic make patch wget dkms
git clone https://github.com/bmw330i/cs8409-macbookpro-popos.git
cd cs8409-macbookpro-popos
sudo ./scripts/install.sh
# reboot, then test:
paplay /usr/share/sounds/alsa/Front_Center.wav
```

Set the default output to **Analog Stereo Output** in Settings → Sound.

---

## Why kernel 7.0 needed extra work

The upstream installer expects an Ubuntu `linux-source-<ver>.tar.bz2` whose top-level
directory is `linux-source-<ver>/`. Kernel.org tarballs unpack as `linux-<ver>/`, so
the DKMS **PRE_BUILD** step fails to extract `sound/hda` and the build dir is missing.
This repo ships a corrected [`dkms.conf.example`](dkms.conf.example) that builds from
the prepared `build/hda` tree and a known-good kernel headers version, plus an install
script that handles the source naming. See [docs/RUNBOOK.md](docs/RUNBOOK.md).

## Make it survive kernel updates (DKMS)

```bash
dkms status snd_hda_macbookpro
# -> snd_hda_macbookpro/0.1, <kernel>, x86_64: installed
```

When System76/Ubuntu ships a new kernel, DKMS rebuilds the module automatically.

## Disable spoken "screen reader" on boot (optional)

If the OS talks at the login screen (Orca + speech-dispatcher), silence it:

```bash
gsettings set org.gnome.desktop.a11y.applications screen-reader-enabled false
systemctl --user mask speech-dispatcher.service
```

---

## Credits & license

This repository **packages and documents** the existing community driver. Full credit:

- **davidjo** — original `snd_hda_macbookpro` CS8409 driver
- **oliveira11670** — fork used here (kernel 6.17+ source reorg support)
- **leifliddy** — installation scripting

The driver is licensed **GPL-2.0** ([LICENSE](LICENSE)). The kernel diffs in
[`patches/`](patches) and `dkms.conf.example` are derived from upstream and remain
**GPL-2.0**. Original automation, scripts, and docs added here are also released under
GPL-2.0 to keep the whole package compatible. See [NOTICE](NOTICE) for attribution.

Upstream: https://codeberg.org/oliveira11670/snd_hda_macbookpro

Not affiliated with Apple or Cirrus Logic. Trademarks belong to their owners.
