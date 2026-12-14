# SunisUpOS GRUB theme

This package contains the Rising U boot-menu theme for SunisUpOS. It installs
the theme in both `/usr/share/grub/themes/sunisupos` and
`/boot/grub/themes/sunisupos` so it remains available early in the boot process.
The branding is centered in the open area between the boot-menu panel and the
right edge of a 16:9 display.
The boot menu uses 56% of the screen width so its selected-item highlight stays
inside the left panel at widescreen and narrower firmware resolutions.
The background uses proportional `fitwidth` scaling so narrower firmware video
modes retain the complete composition instead of cropping the right-side mark.

When replacing the retired MyLastArch Viper theme, the package migrates the
existing `/etc/default/grub` theme path, sets `GRUB_DISABLE_BOOTNEXT=true`, and
regenerates an existing `grub.cfg`. It preserves the original defaults in a
`.pre-sunisupos` backup before making changes.

The editable artwork is retained as SVG. The PNG files consumed by GRUB can be
regenerated with:

```sh
rsvg-convert -w 1920 -h 1080 background.svg -o background.png
rsvg-convert -w 8 -h 8 select.svg -o select_c.png
rsvg-convert -w 8 -h 2 select.svg -o select_n.png
rsvg-convert -w 8 -h 2 select.svg -o select_s.png
rsvg-convert -w 2 -h 8 select.svg -o select_e.png
rsvg-convert -w 2 -h 8 select.svg -o select_w.png
rsvg-convert -w 2 -h 2 select.svg -o select_ne.png
rsvg-convert -w 2 -h 2 select.svg -o select_nw.png
rsvg-convert -w 2 -h 2 select.svg -o select_se.png
rsvg-convert -w 2 -h 2 select.svg -o select_sw.png
rsvg-convert -w 64 -h 64 icon.svg -o sunisupos.png
cp sunisupos.png arch.png
cp sunisupos.png gnu-linux.png
rsvg-convert -w 1920 -h 1080 preview.svg -o preview.png
```

## Build and repository workflow

Run `./build-sunisupos-grub-theme.sh` from this directory. The script:

1. refreshes the checksums and `.SRCINFO`;
2. performs a clean package build and creates a detached signature;
3. verifies the package signature;
4. copies the package and signature to
   `$HOME/MYLASTARCH/mylastarch_repo/x86_64`; and
5. runs that repository's `update_repo.sh` script.

The build stops without updating the repository if packaging or signature
verification fails.
