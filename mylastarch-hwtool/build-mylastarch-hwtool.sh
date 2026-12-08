#!/usr/bin/env bash
set -euo pipefail

destination="$HOME/MYLASTARCH/mylastarch_repo/x86_64"

updpkgsums
makepkg --cleanbuild --clean --force --sign
install -m 0644 mylastarch-hwtool-*.pkg.tar.zst "$destination/"
install -m 0644 mylastarch-hwtool-*.pkg.tar.zst.sig "$destination/"

printf 'Package and signature copied to %s\n' "$destination"
