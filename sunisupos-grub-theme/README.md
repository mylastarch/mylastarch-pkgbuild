# SunisUpOS GRUB theme

This package contains the Rising U boot-menu theme for SunisUpOS. It installs
the theme in both `/usr/share/grub/themes/sunisupos` and
`/boot/grub/themes/sunisupos` so it remains available early in the boot process.

The package does not modify `/etc/default/grub` or regenerate `grub.cfg`.
SunisUpOS system configuration will perform that migration separately after the
theme has been reviewed and approved.

The editable artwork is retained as SVG. The PNG files consumed by GRUB can be
regenerated with:

```sh
rsvg-convert -w 1920 -h 1080 background.svg -o background.png
rsvg-convert -w 32 -h 32 select.svg -o select_c.png
rsvg-convert -w 64 -h 64 icon.svg -o sunisupos.png
cp sunisupos.png arch.png
cp sunisupos.png gnu-linux.png
rsvg-convert -w 1920 -h 1080 preview.svg -o preview.png
```
