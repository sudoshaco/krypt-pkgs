# krypt-pkgs

Pacman-Paket-Repo für [Krypt OS](https://github.com/sudoshaco/krypt-os) —
hostet Pakete die nicht in den offiziellen Arch-Repos (`extra`, `core`) sind,
allen voran den **Xen-Hypervisor**.

## Was hier liegt

```
packages/<name>/PKGBUILD     Build-Recipe pro Paket (folgt Arch-Convention)
.github/workflows/build.yml  CI: baut alle Pakete, schreibt Repo-DB, lädt sie als GitHub Release "latest" hoch
scripts/                     Lokale Build-/Sync-Helfer
docs/                        Wie man Pakete hinzufügt, wie das Repo gepflegt wird
```

Releases werden unter dem Tag **`latest`** veröffentlicht und kontinuierlich
überschrieben. Pacman holt sich von dort die DB und Pakete:

```
Server = https://github.com/sudoshaco/krypt-pkgs/releases/download/latest
```

## Wie Krypt OS das Repo benutzt

Der Krypt-OS-Installer (`installer/steps/install.py`) trägt beim Installieren
folgendes in `/etc/pacman.conf` ein:

```ini
[krypt]
SigLevel = Optional TrustAll
Server = https://github.com/sudoshaco/krypt-pkgs/releases/download/latest
```

Danach läuft `pacman -Sy && pacman -S xen` und der Hypervisor ist installiert.
`grub-mkconfig` erkennt anschließend `xen.gz` und schreibt einen Multiboot2-
Eintrag, der beim nächsten Boot Xen lädt statt Linux direkt.

## Wie ich ein neues Paket hinzufüge

1. `packages/<name>/PKGBUILD` anlegen (oder von AUR mit `git clone https://aur.archlinux.org/<name>.git packages/<name>` ziehen).
2. `packages/<name>/.SRCINFO` ist optional — der CI ignoriert ihn.
3. Commit + push → CI baut, lädt automatisch hoch.

Details siehe `docs/ADD-PACKAGE.md`.

## CI manuell triggern

GitHub → Actions → "Build Krypt Packages" → "Run workflow".

Oder lokal:
```
./scripts/build-local.sh xen     # baut nur xen, gibt .pkg.tar.zst aus
```

## Sicherheit

Aktuell ist `SigLevel = Optional TrustAll` — Pakete werden nicht signiert.
Für Production:
1. GPG-Key generieren, in `~/.gnupg/`
2. `makepkg --sign` im CI mit GitHub Secret als Key
3. `SigLevel = Required DatabaseTrustedOnly` in pacman.conf

## Lizenz

Build-Scripts: MIT. Die einzelnen Pakete (Xen etc.) behalten ihre Original-Lizenzen.
