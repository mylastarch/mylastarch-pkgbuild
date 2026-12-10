#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_DIR="${HOME}/MYLASTARCH/mylastarch_repo/x86_64"
REPO_UPDATE_SCRIPT="${REPO_DIR}/update_repo.sh"
SIGNING_KEY='8AAE0E318E1D0CC67E0701D61586944F88E28C65'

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

status() {
    printf '%b%s%b\n' "$CYAN" "$1" "$RESET"
}

fail() {
    printf 'ERROR: %s\n' "$1" >&2
    exit 1
}

printf '%b%s%b\n' "$GREEN" '##################################################################' "$RESET"
printf '%bBuilding and signing the SunisUpOS Plymouth theme%b\n' "$GREEN" "$RESET"
printf '%b%s%b\n' "$GREEN" '##################################################################' "$RESET"

command -v updpkgsums >/dev/null || fail 'updpkgsums is not installed.'
command -v makepkg >/dev/null || fail 'makepkg is not installed.'
command -v gpg >/dev/null || fail 'gpg is not installed.'
[[ -d $REPO_DIR ]] || fail "Repository directory not found: $REPO_DIR"
[[ -f $REPO_UPDATE_SCRIPT ]] || fail "Repository update script not found: $REPO_UPDATE_SCRIPT"

status 'Refreshing source checksums and .SRCINFO'
updpkgsums
srcinfo_tmp=$(mktemp)
trap 'rm -f "$srcinfo_tmp"' EXIT
makepkg --printsrcinfo > "$srcinfo_tmp"
install -m 0644 "$srcinfo_tmp" .SRCINFO

package=$(makepkg --packagelist | head -n 1)
[[ -n $package ]] || fail 'Could not determine the package output name.'
signature="${package}.sig"

status "Building and signing with SunisUpOS key $SIGNING_KEY"
makepkg --cleanbuild --clean --force --sign --key "$SIGNING_KEY"

[[ -f $package ]] || fail "Package was not produced: $package"
[[ -f $signature ]] || fail "Package signature is missing: $signature"

status 'Verifying the detached package signature'
gpg --verify "$signature" "$package"

status "Copying the signed package into $REPO_DIR"
install -m 0644 "$package" "$signature" "$REPO_DIR/"

status 'Regenerating the repository database'
(
    cd "$REPO_DIR"
    bash "$REPO_UPDATE_SCRIPT"
)

printf '%bSunisUpOS Plymouth theme package build completed successfully.%b\n' "$GREEN" "$RESET"
printf 'Package: %s\n' "$(basename -- "$package")"
printf 'Signature: %s\n' "$(basename -- "$signature")"
