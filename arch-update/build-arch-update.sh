#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_DIR="$HOME/MYLASTARCH/mylastarch_repo/x86_64"

cd "$SCRIPT_DIR"

if [[ -t 1 ]]; then
  GREEN='\033[1;32m'
  CYAN='\033[1;36m'
  RESET='\033[0m'
else
  GREEN=''
  CYAN=''
  RESET=''
fi

printf '%b%s%b\n' "$GREEN" '##################################################################' "$RESET"
printf '%bBuilding and signing Arch Update for MyLastArch%b\n' "$GREEN" "$RESET"
printf '%b%s%b\n' "$GREEN" '##################################################################' "$RESET"

printf '%bRefreshing source checksums and .SRCINFO%b\n' "$CYAN" "$RESET"
updpkgsums
makepkg --printsrcinfo > .SRCINFO

printf '%bBuilding with clean sources, dependency handling, and signing%b\n' "$CYAN" "$RESET"
makepkg --cleanbuild --clean --syncdeps --sign

package=$(find "$SCRIPT_DIR" -maxdepth 1 -type f \
  -name 'arch-update-*.pkg.tar.zst' ! -name '*.sig' \
  -printf '%T@ %p\n' | sort -nr | head -n1 | cut -d' ' -f2-)
[[ -n $package ]] || { printf 'No Arch Update package was produced.\n' >&2; exit 1; }
signature="${package}.sig"
[[ -f $signature ]] || { printf 'Package signature is missing: %s\n' "$signature" >&2; exit 1; }

printf '%bVerifying the package signature%b\n' "$CYAN" "$RESET"
gpg --verify "$signature" "$package"

printf '%bCopying the signed package into the MyLastArch repository%b\n' "$CYAN" "$RESET"
install -m 0644 "$package" "$signature" "$REPO_DIR/"

printf '%bRegenerating the repository database%b\n' "$CYAN" "$RESET"
(cd "$REPO_DIR" && bash ./update_repo.sh)

printf '%bArch Update package build completed successfully.%b\n' "$GREEN" "$RESET"
