#!/bin/bash
# scripts/build-repo-db.sh — pacman-Repo-DB aus lokalen .pkg.tar.zst bauen
#
# Sammelt alle gebauten Pakete und macht eine pacman-konforme Repo-DB.
# Im CI macht das `build.yml` selbst; dieses Script ist für lokale Tests.
#
# Verwendung:
#   ./scripts/build-repo-db.sh           # Output nach ./out/
#   ./scripts/build-repo-db.sh /tmp/x    # Output nach /tmp/x/

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${1:-${REPO_ROOT}/out}"

mkdir -p "${OUT_DIR}"

# Alle .pkg.tar.zst aus packages/ ins out-Verzeichnis kopieren
find "${REPO_ROOT}/packages" -maxdepth 2 -name '*.pkg.tar.zst' -exec cp -v {} "${OUT_DIR}/" \;

cd "${OUT_DIR}"
if ! ls *.pkg.tar.zst >/dev/null 2>&1; then
    echo "Keine Pakete in ${OUT_DIR} — erst './scripts/build-local.sh <pkg>' laufen lassen." >&2
    exit 1
fi

# repo-add: schreibt krypt.db, krypt.db.tar.gz, krypt.files, krypt.files.tar.gz
repo-add krypt.db.tar.gz *.pkg.tar.zst

# Symlinks (krypt.db → krypt.db.tar.gz) zu echten Files auflösen für Upload
for f in krypt.db krypt.files; do
    if [[ -L "${f}" ]]; then
        target=$(readlink "${f}")
        cp --remove-destination "${target}" "${f}"
    fi
done

sha256sum *.pkg.tar.zst *.db *.db.tar.gz *.files *.files.tar.gz 2>/dev/null > SHA256SUMS || true

echo ""
echo "✓ Repo-DB fertig in ${OUT_DIR}:"
ls -lh
