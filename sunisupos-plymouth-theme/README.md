# SunisUpOS Plymouth theme

This package provides the SunisUpOS Rising U startup theme for Plymouth. It
includes a responsive boot splash, a progress indicator, and an accessible
password dialogue for encrypted-disk prompts. During startup, the sun rises
gently inside the stationary `U`, its rays pulse, and the surrounding glow
breathes softly. The enhanced animation assembles the mark in three visible
stages: the U shell enters from the left, the sun drops into the center, and
the rays enter from the right. The completed symbol continues with a stronger
sun-rise and glow pulse so activity remains easy to see during the rest of the
boot. The assembly and breathing cycle use a deliberate, slower pace so each
part remains visible on typical hardware. The wordmark artwork is optically
centered inside its canvas, matching the centered progress indicator.

The package installs `sunisupos-enable-plymouth`, which:

- selects the SunisUpOS Plymouth theme;
- inserts the `plymouth` mkinitcpio hook immediately after `systemd` or `udev`;
- adds `splash` to the GRUB default kernel command line;
- rebuilds installed-system initramfs images; and
- regenerates an existing GRUB configuration.

The helper deliberately detects and skips the ArchISO live-media hook chain.
The ISO remains bootable with its purpose-built `archiso` initramfs, while the
installed target is configured through the Calamares installation workflow.

Configuration backups use the suffix `.pre-sunisupos-plymouth` and are only
created once.

## Rebuild the artwork

Run these commands from the package directory:

```sh
rsvg-convert -w 256 -h 256 symbol-light.svg -o symbol.png
rsvg-convert -w 256 -h 256 symbol-shell.svg -o symbol-shell.png
rsvg-convert -w 256 -h 256 symbol-sun.svg -o symbol-sun.png
rsvg-convert -w 256 -h 256 symbol-rays.svg -o symbol-rays.png
rsvg-convert -w 540 -h 114 wordmark-light.svg -o wordmark.png
rsvg-convert glow.svg -o glow.png
rsvg-convert progress-box.svg -o progress-box.png
rsvg-convert progress-bar.svg -o progress-bar.png
rsvg-convert dialog-box.svg -o dialog-box.png
rsvg-convert entry.svg -o entry.png
rsvg-convert bullet.svg -o bullet.png
rsvg-convert lock.svg -o lock.png
rsvg-convert preview.svg -o preview.png
```

## Package and repository workflow

Run `./build-sunisupos-plymouth-theme.sh`. The script refreshes checksums and
`.SRCINFO`, builds and signs the package with the SunisUpOS package-signing
key, verifies the signature, copies both artifacts to `mylastarch_repo`, and
regenerates the repository database.
