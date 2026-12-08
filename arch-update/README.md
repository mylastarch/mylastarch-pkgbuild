# Arch Update package maintenance

This directory builds the `arch-update` package published in the MyLastArch
repository. The recipe tracks the stable upstream release and is based on the
upstream maintainer's AUR packaging.

When upstream releases a new version:

1. Change `pkgver` and reset `pkgrel=1` in `PKGBUILD`.
2. Run `updpkgsums` to update the source checksum.
3. Run `makepkg --cleanbuild --clean --syncdeps` on an Arch build machine.
4. Inspect the package with `namcap PKGBUILD *.pkg.tar.zst` when available.
5. Sign the package with the MyLastArch repository signing key.
6. Copy the package and detached signature to `mylastarch_repo/x86_64/`.
7. Regenerate the repository database and publish the repository.

For the normal workflow, update `pkgver` and `pkgrel`, then run:

```bash
./build-arch-update.sh
```

The script refreshes checksums and `.SRCINFO`, performs a clean signed build,
verifies the detached signature, copies both files into the binary repository,
and regenerates the repository database. It intentionally does not commit or
push either Git repository; review those changes before publishing.

Do not copy private signing keys into this directory or commit them to Git.
