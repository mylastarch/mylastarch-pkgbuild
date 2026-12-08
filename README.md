# MY LAST ARCH PKGBUILDs

This repository contains PKGBUILDs used to create packages for the MY LAST
ARCH distribution and ISO.

It includes distribution configuration, Calamares integration, themes,
keyring and mirror configuration, desktop settings, installation helpers, and
selected third-party packages.

## Package workflow

Before building a package:

1. Review its `PKGBUILD` and source repository.
2. Update `pkgver` when the upstream or distribution version changes.
3. Increment `pkgrel` whenever packaging changes require a new build of the
   same version.
4. Run `bash -n PKGBUILD` and inspect `makepkg --printsrcinfo`.
5. Build with `makepkg` in the package directory.
6. Test the resulting package before publishing it.
7. Add the signed package to the MY LAST ARCH repository and update the
   repository database.

Packages referenced by the Archiso profile must be published and resolvable
from `mylastarch_repo` before building a release ISO.
