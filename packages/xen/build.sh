#!/bin/bash
# packages/xen/build.sh — Xen Hypervisor Build via AUR-PKGBUILD
#
# Wird vom CI in einem Arch-Container als User "builder" aufgerufen.
# Kann lokal mit `./scripts/build-local.sh xen` getestet werden.
#
# Strategie: AUR-PKGBUILD frisch klonen, makepkg -s laufen lassen.
# Vorteil gegenüber gevendortem PKGBUILD: bleibt immer aktuell, weniger Wartung.
#
# Build-Zeit: ~25-45 min (Xen + tools + docs).
# Output: xen-X.Y.Z-N-x86_64.pkg.tar.zst neben diesem Script.

set -euo pipefail

PKG_NAME="xen"
AUR_URL="https://aur.archlinux.org/${PKG_NAME}.git"
THIS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="${THIS_DIR}/src/${PKG_NAME}"

echo "── Krypt-Pkgs: build ${PKG_NAME} ──"

# Sauberen Quellbaum: bei Re-Builds nichts altes verschleppen.
rm -rf "${SRC_DIR}"
mkdir -p "$(dirname "${SRC_DIR}")"

# AUR-Recipe klonen.
git clone --depth=1 "${AUR_URL}" "${SRC_DIR}"
cd "${SRC_DIR}"

# Welche Version werden wir bauen?  (Für Sichtbarkeit im CI-Log.)
if [[ -f PKGBUILD ]]; then
    pkgver=$(awk -F= '/^pkgver=/{print $2; exit}' PKGBUILD)
    pkgrel=$(awk -F= '/^pkgrel=/{print $2; exit}' PKGBUILD)
    echo "  Version: ${pkgver}-${pkgrel}"
fi

# Bauen. Optionen:
#   -s : fehlende Deps installieren (mit sudo)
#   --noconfirm : keine Prompts
#   --skippgpcheck : AUR-Recipe oft mit fehlenden Maintainer-Keys
#   --clean-build und --cleanbuild gibt's beide; wir wollen kein chroot.
makepkg -s --noconfirm --skippgpcheck --noprogressbar

# Output: alle .pkg.tar.zst in das Paket-Verzeichnis kopieren, damit der
# CI-Top-Level sie einsammeln kann.
mv -v *.pkg.tar.zst "${THIS_DIR}/"

echo "── Done: ${PKG_NAME} ──"
ls -lh "${THIS_DIR}/"*.pkg.tar.zst
