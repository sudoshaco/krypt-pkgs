# Ein neues Paket zum Krypt-Repo hinzufügen

## Aus AUR holen

Wenn das Paket im AUR existiert und du es nur durchschleifen willst —
PKGBUILD klonen ist *nicht* die robusteste Lösung weil AUR-Updates dann
nicht automatisch ankommen. Besser: ein `build.sh` schreiben das zur
Build-Zeit klont. Schau dir `packages/xen/build.sh` als Vorlage an.

Skelett für ein neues Paket `foo`:

```bash
mkdir -p packages/foo
cp packages/xen/build.sh packages/foo/build.sh
# Editiere PKG_NAME, AUR_URL — fertig.
```

Commit + push → CI baut, lädt automatisch hoch.

## Eigenes PKGBUILD (selbstgeschrieben)

Wenn du ein eigenes Paket bauen willst (z. B. krypt-eigene Binaries die
nicht aus AUR kommen):

```bash
mkdir -p packages/krypt-foo
$EDITOR packages/krypt-foo/PKGBUILD
```

Die CI ruft `makepkg -s --noconfirm --skippgpcheck` auf wenn kein `build.sh`
existiert. PKGBUILD-Reference: https://wiki.archlinux.org/title/PKGBUILD

## Build lokal testen bevor du pushst

```bash
./scripts/build-local.sh foo
./scripts/build-repo-db.sh /tmp/krypt-test
ls /tmp/krypt-test/
```

Output sollte enthalten: `foo-*.pkg.tar.zst`, `krypt.db`, `krypt.db.tar.gz`.

Auf Nicht-Arch-Systemen im Docker-Container:
```bash
docker run --rm -v "$PWD:/work" -w /work archlinux:latest bash -c '
  pacman -Syu --noconfirm base-devel git sudo
  useradd -m b && echo "b ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers
  sudo -u b ./scripts/build-local.sh foo
'
```

## Was wenn der Build im CI fehlschlägt

GitHub Actions → "Build Krypt Packages" → fehlgeschlagener Run → Logs lesen.

Häufige Probleme:
- **Fehlende Make-Dep**: AUR-PKGBUILD braucht ein Paket das die CI-Base
  nicht hat. → Ins `build.yml` zu `pacman -Syu --noconfirm` hinzufügen.
- **Source-Download 404**: Upstream-URL im PKGBUILD veraltet. → Im AUR
  schon gefixt? `./scripts/build-local.sh <pkg> --clean` lokal nachstellen.
- **PGP-Check schlägt fehl**: trotz `--skippgpcheck` haben manche PKGBUILDs
  `validpgpkeys=()` Pflichteinträge. → Key importieren, im `build.sh` vor
  makepkg: `gpg --recv-keys <KEY>`.

## Pakete entfernen

Verzeichnis löschen, committen, pushen. CI baut beim nächsten Lauf ohne
das Paket und schreibt eine neue DB ohne den Eintrag.
