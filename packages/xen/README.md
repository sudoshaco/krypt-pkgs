# xen

Xen-Hypervisor (Typ-1) für Krypt OS dom0.

## Quelle

PKGBUILD wird zur Build-Zeit aus dem AUR geklont:
https://aur.archlinux.org/packages/xen

Wir vendoren das PKGBUILD bewusst **nicht**, damit Security-Updates aus dem
AUR ohne manuelles Tracking ankommen. Im Gegenzug: Build ist nicht deterministisch
über die Zeit, ein neuer CI-Run liefert vielleicht eine neuere xen-Version.

## Build lokal

```
./build.sh
```

Erfordert Arch Linux (oder einen Arch-Container) und `base-devel`.
Build-Zeit: 25–45 min, Output: ~50 MB Paket.

## Tests im QEMU-dom0

Nach `pacman -U xen-*.pkg.tar.zst` + `grub-mkconfig -o /boot/grub/grub.cfg`
sollte beim Reboot ein zusätzlicher GRUB-Eintrag erscheinen:

```
Krypt OS, with Xen hypervisor, Linux linux-lts
```

Nach Boot:
```
$ xl info | head -3
host                   : krypt-os
release                : 6.x.y-lts
xen_major              : 4
```
