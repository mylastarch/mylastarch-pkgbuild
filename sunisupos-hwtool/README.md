# SunisUpOS Hardware Tool

`sunisupos-hwtool` detects and manages hardware profiles for:

The legacy `mylastarch-hwtool` command remains available as a compatibility
wrapper during the distribution-name transition.

- Intel `i915` and Xe graphics
- AMD `amdgpu` and legacy Radeon graphics
- NVIDIA open kernel modules for Turing and newer GPUs
- Nouveau for older NVIDIA GPUs
- VMware, VirtualBox, and QEMU/KVM guests
- Broadcom wireless adapters supported by `broadcom-wl-dkms`

The profile-oriented design was inspired by EndeavourOS `eos-hwtool`, which
is GPL-3.0 software. This implementation uses MyLastArch package choices,
`mkinitcpio` drop-in configuration, 64-bit profiles, and conditional Broadcom
WL configuration.

## Commands

Display the recommended profiles:

```bash
sunisupos-hwtool --recommended
```

Check whether their packages are installed:

```bash
sunisupos-hwtool --check
```

Install or repair the recommended profiles on a fully updated system:

```bash
sudo sunisupos-hwtool --install-recommended
```

Install or remove a named profile:

```bash
sudo sunisupos-hwtool --install nvidia_open
sudo sunisupos-hwtool --remove nvidia_open
```

The November ISO invokes `--configure-installed` during Calamares
finalization. This writes the matching early-module list to
`/etc/mkinitcpio.conf.d/90-mylastarch-hardware.conf`, enables detected VM
services, applies Broadcom WL blacklists only when compatible hardware is
found, and rebuilds the installed system's initramfs.

## Testing

Run the non-destructive simulated detection tests:

```bash
bash tests/run-detection-tests.sh ./sunisupos-hwtool
```

Physical release testing should cover an Intel-only computer, an
Intel/NVIDIA hybrid computer, the Broadcom MacBook Pro, and at least one VM.
