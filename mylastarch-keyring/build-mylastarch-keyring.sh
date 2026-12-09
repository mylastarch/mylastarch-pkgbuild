#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_DIR="${HOME}/MYLASTARCH/mylastarch_repo/x86_64"
REPO_UPDATE_SCRIPT="${REPO_DIR}/update_repo.sh"
SIGNING_KEY='8AAE0E318E1D0CC67E0701D61586944F88E28C65'

cd "$SCRIPT_DIR"

fail() {
    printf 'ERROR: %s\n' "$1" >&2
    exit 1
}

[[ -d $REPO_DIR ]] || fail "Repository directory not found: $REPO_DIR"
[[ -f $REPO_UPDATE_SCRIPT ]] || fail "Repository update script not found: $REPO_UPDATE_SCRIPT"

printf 'Refreshing keyring checksums and .SRCINFO\n'
updpkgsums
srcinfo_tmp=$(mktemp)
trap 'rm -f "$srcinfo_tmp"' EXIT
makepkg --printsrcinfo > "$srcinfo_tmp"
install -m 0644 "$srcinfo_tmp" .SRCINFO

package=$(makepkg --packagelist | head -n 1)
[[ -n $package ]] || fail 'Could not determine the package output name.'
signature="${package}.sig"

printf 'Building and signing with SunisUpOS key %s\n' "$SIGNING_KEY"
makepkg --cleanbuild --clean --force --sign --key "$SIGNING_KEY"
[[ -f $package ]] || fail "Package was not produced: $package"
[[ -f $signature ]] || fail "Package signature is missing: $signature"
gpg --verify "$signature" "$package"

printf 'Copying package and signature to %s\n' "$REPO_DIR"
install -m 0644 "$package" "$signature" "$REPO_DIR/"

printf 'Regenerating repository database\n'
(
    cd "$REPO_DIR"
    bash "$REPO_UPDATE_SCRIPT"
)

printf 'Keyring package completed successfully: %s\n' "$(basename -- "$package")"
