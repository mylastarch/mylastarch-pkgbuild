# SunisUpOS one-command upgrade

This package converts a complete MYLASTARCH installation to SunisUpOS and
repairs the branding and graphical boot configuration in one package step:

```bash
sudo pacman -Syu sunisupos-upgrade
```

The package installs the current SunisUpOS keyring, migration payload, GRUB
theme, Plymouth theme, and hardware tool. A systemd one-shot service waits for
the package transaction to release the pacman lock, then runs the full identity
migration, rebuilds the Plymouth configuration, and confirms the SunisUpOS
theme is embedded in every normal initramfs image.

The computer is never rebooted automatically. A shutdown and sleep inhibitor
remains active while migration, initramfs rebuilding, GRUB regeneration, and
verification are running. Monitor progress with:

```bash
systemctl status sunisupos-upgrade.service
journalctl -fu sunisupos-upgrade.service
```

Results are also written to `/var/lib/sunisupos-upgrade/status` and the full
output is saved in `/var/log/sunisupos-upgrade.log`.

Do not reboot until the status file contains `Result=success`.

An exclusive process lock prevents package hooks, service starts, or manual
invocations from running GRUB and initramfs generation concurrently. If an
upgrade is already active, additional invocations exit without disturbing its
result.

The operation is safe to rerun on an already migrated SunisUpOS installation.
It deliberately refuses ordinary Arch installations and converter-created Arch
systems so their identity cannot be changed accidentally.
