#!/bin/bash
# scripts/build-local.sh — ein einzelnes Paket lokal bauen
#
# Verwendung:
#   ./scripts/build-local.sh xen          # baut packages/xen/
#   ./scripts/build-local.sh xen --clean  # rm -rf src/pkg/ vorher
#
# Voraussetzungen: Arch Linux + base-devel.
# Auf Nicht-Arch-Systemen: in einem Container laufen lassen:
#   docker run --rm -v "$PWD:/work" -w /work archlinux:latest \
#       bash -c 'pacman -Syu --noconfirm base-devel git sudo && \
#                useradd -m b && echo "b ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers && \
#                sudo -u b ./scripts/build-local.sh xen'

set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <package-name> [--clean]" >&2
    echo "Available packages:" >&2
    for d in packages/*/; do echo "  - $(basename "$d")" >&2; done
    exit 2
fi

PKG="$1"
CLEAN=0
[[ "${2:-}" == "--clean" ]] && CLEAN=1

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PKG_DIR="${REPO_ROOT}/packages/${PKG}"

[[ -d "${PKG_DIR}" ]] || { echo "Paket nicht gefunden: ${PKG_DIR}" >&2; exit 1; }

if [[ ${CLEAN} -eq 1 ]]; then
    rm -rf "${PKG_DIR}/src" "${PKG_DIR}/pkg" "${PKG_DIR}"/*.pkg.tar.zst
fi

if [[ -x "${PKG_DIR}/build.sh" ]]; then
    cd "${PKG_DIR}"
    ./build.sh
elif [[ -f "${PKG_DIR}/PKGBUILD" ]]; then
    cd "${PKG_DIR}"
    makepkg -s --noconfirm --skippgpcheck
else
    echo "Weder build.sh noch PKGBUILD in ${PKG_DIR}" >&2
    exit 1
fi

echo ""
echo "✓ ${PKG} gebaut:"
ls -lh "${PKG_DIR}"/*.pkg.tar.zst
