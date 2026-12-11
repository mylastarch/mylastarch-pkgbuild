#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_DIR="${HOME}/MYLASTARCH/mylastarch_repo/x86_64"
REPO_UPDATE_SCRIPT="${REPO_DIR}/update_repo.sh"
SIGNING_KEY='8AAE0E318E1D0CC67E0701D61586944F88E28C65'
REQUIRED_KPMCORE='26.12.0'

cd "$SCRIPT_DIR"

fail() {
    printf 'ERROR: %s\n' "$1" >&2
    exit 1
}

status() {
    printf '\n==> %s\n' "$1"
}

for command in makepkg gpg pacman vercmp bsdtar readelf; do
    command -v "$command" >/dev/null || fail "$command is not installed."
done

[[ -d $REPO_DIR ]] || fail "Repository directory not found: $REPO_DIR"
[[ -f $REPO_UPDATE_SCRIPT ]] || fail "Repository update script not found: $REPO_UPDATE_SCRIPT"

installed_kpmcore=$(pacman -Q kpmcore 2>/dev/null | awk '{print $2}')
[[ -n $installed_kpmcore ]] || fail 'kpmcore is not installed.'
if (( $(vercmp "$installed_kpmcore" "$REQUIRED_KPMCORE") < 0 )); then
    fail "kpmcore $installed_kpmcore is installed; update the system to $REQUIRED_KPMCORE or newer first."
fi

status "Building against kpmcore $installed_kpmcore"
srcinfo_tmp=$(mktemp)
extract_dir=$(mktemp -d)
trap 'rm -f "$srcinfo_tmp"; rm -rf "$extract_dir"' EXIT
makepkg --printsrcinfo > "$srcinfo_tmp"
install -m 0644 "$srcinfo_tmp" .SRCINFO

package=$(makepkg --packagelist | head -n 1)
[[ -n $package ]] || fail 'Could not determine the package output name.'
signature="${package}.sig"

makepkg --cleanbuild --clean --force --syncdeps

status "Signing with SunisUpOS key $SIGNING_KEY"
rm -f -- "$signature"
gpg --detach-sign --local-user "$SIGNING_KEY" -- "$package"

[[ -f $package ]] || fail "Package was not produced: $package"
[[ -f $signature ]] || fail "Package signature is missing: $signature"

status 'Verifying the package signature and kpmcore ABI dependency'
gpg --verify "$signature" "$package"
bsdtar -xf "$package" -C "$extract_dir"
if ! readelf -d "$extract_dir/usr/lib/libcalamares.so."* 2>/dev/null | grep -q 'libkpmcore.so.14'; then
    fail 'The rebuilt package does not require libkpmcore.so.14.'
fi

status "Copying the signed package into $REPO_DIR"
install -m 0644 "$package" "$signature" "$REPO_DIR/"

status 'Regenerating the repository database'
(
    cd "$REPO_DIR"
    bash "$REPO_UPDATE_SCRIPT"
)

printf '\nCalamares rebuild completed successfully.\n'
printf 'Package: %s\n' "$(basename -- "$package")"
printf 'Signature: %s\n' "$(basename -- "$signature")"
