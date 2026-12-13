#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_DIR="${HOME}/MYLASTARCH/mylastarch_repo/x86_64"
REPO_UPDATE_SCRIPT="${REPO_DIR}/update_repo.sh"
SIGNING_KEY='8AAE0E318E1D0CC67E0701D61586944F88E28C65'

cd "$SCRIPT_DIR"
fail() { printf 'ERROR: %s\n' "$1" >&2; exit 1; }
status() { printf '\n==> %s\n' "$1"; }

for command in makepkg gpg updpkgsums; do
    command -v "$command" >/dev/null || fail "$command is not installed."
done
[[ -d $REPO_DIR ]] || fail "Repository directory not found: $REPO_DIR"
[[ -f $REPO_UPDATE_SCRIPT ]] || fail "Repository update script not found: $REPO_UPDATE_SCRIPT"

status 'Validating both transition signing keys'
for fingerprint in \
    97EFD43528962710B9E6ED2EC8B25E49B0428123 \
    8AAE0E318E1D0CC67E0701D61586944F88E28C65; do
    gpg --show-keys --with-colons sunisupos.gpg | grep -q "^fpr:::::::::$fingerprint:" || \
        fail "Missing expected key $fingerprint"
done
cmp -s sunisupos.gpg mylastarch.gpg || fail 'Compatibility keyring differs from canonical keyring.'

status 'Refreshing checksums and package metadata'
updpkgsums
srcinfo_tmp=$(mktemp)
trap 'rm -f "$srcinfo_tmp"' EXIT
makepkg --printsrcinfo > "$srcinfo_tmp"
install -m 0644 "$srcinfo_tmp" .SRCINFO
package=$(makepkg --packagelist | head -n1)
[[ -n $package ]] || fail 'Could not determine the package output name.'
signature="${package}.sig"

status "Building and signing with SunisUpOS key $SIGNING_KEY"
makepkg --cleanbuild --clean --force --sign --key "$SIGNING_KEY"
gpg --verify "$signature" "$package"

status "Publishing into $REPO_DIR"
install -m 0644 "$package" "$signature" "$REPO_DIR/"
(cd "$REPO_DIR" && bash "$REPO_UPDATE_SCRIPT")

printf '\nKeyring package build completed successfully.\n'
printf 'Package: %s\n' "$(basename -- "$package")"
printf 'Signature: %s\n' "$(basename -- "$signature")"
