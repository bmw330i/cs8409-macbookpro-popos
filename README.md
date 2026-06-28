# Fix No Sound on Intel MacBook Pro (Cirrus CS8409) — Any Linux Distro + DKMS

**Get speakers and headphones working on an Intel MacBook Pro running Linux**, using a
patched `snd-hda-codec-cs8409` driver packaged for **DKMS** so it survives kernel
updates. This is a kernel module, so it is **distro-agnostic** — Debian, Kali, Ubuntu,
Pop!_OS, Fedora, Arch, Void all share the same fix. Verified on **MacBookPro14,1** /
Pop!_OS 24.04 (kernel 7.0.x).

> If you bought an Intel MacBook Pro (2016–2017) and installed Linux only to discover
> the speakers are silent — on **Debian, Kali, Ubuntu, Pop!_OS, Fedora, Arch** or any
> other distro — this repo is for you. The internal audio uses an Apple **Cirrus Logic
> CS8409 / CS42L83** codec that mainline Linux does not drive. A community out-of-tree
> driver fixes it; this repo makes installing and **persisting** it across kernel
> upgrades straightforward, on whatever distro you run.

Keywords: MacBook Pro no sound Linux, CS8409, CS42L83, snd-hda-codec-cs8409,
MacBookPro14,1 / 14,2 / 14,3, Debian audio fix, Kali no sound, Ubuntu 24.04 audio fix,
Pop!_OS speakers not working, Fedora, Arch, DKMS, Cirrus codec, Apple T1 audio.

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
# Debian / Kali / Ubuntu / Pop!_OS:
sudo apt install -y gcc linux-headers-generic make patch wget dkms
git clone https://github.com/bmw330i/intel-macbook-cs8409-linux-sound.git
cd intel-macbook-cs8409-linux-sound
sudo ./scripts/install.sh
# reboot, then test:
paplay /usr/share/sounds/alsa/Front_Center.wav
```

Set the default output to **Analog Stereo Output** in Settings → Sound.

## Other distros (same module, different packages)

The driver is identical everywhere; only the dependency package names differ:

| Distro | Install build deps |
|--------|--------------------|
| Debian / Kali / Ubuntu / Pop!_OS | `apt install gcc linux-headers-generic make patch wget dkms` |
| Fedora | `dnf install gcc kernel-devel make patch wget dkms` |
| Arch | `pacman -S gcc linux-headers make patch wget dkms` |
| Void | `xbps-install -S gcc make linux-headers patch wget dkms` |

Then run `sudo ./scripts/install.sh`. If you hit no sound on **Debian, Kali, Mint, or
any other distro**, it is the same CS8409 codec — this fix applies.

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

## Build your own version (other distro / kernel)

Because this is an out-of-tree kernel module, you can rebuild it for any distro or
kernel yourself:

1. Install build deps for your distro (table above) + the **matching kernel headers**.
2. Clone upstream: `git clone https://codeberg.org/oliveira11670/snd_hda_macbookpro`.
3. Run `sudo bash install.cirrus.driver.sh` (auto-detects pre/post 6.17 kernels).
4. Persist with DKMS — see [docs/RUNBOOK.md](docs/RUNBOOK.md). On kernels where the
   `linux-source-<ver>.tar.bz2` naming differs, drop `PRE_BUILD` and build from the
   prepared `build/hda` tree (this repo's `dkms.conf.example`).
5. Verify: `cat /sys/module/snd_hda_codec_cs8409/srcversion` should be the patched
   value, not the stock one.

PRs welcome with verified results for Debian, Kali, Fedora, Arch, or other models
(MacBookPro14,2 / 14,3, etc.).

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
