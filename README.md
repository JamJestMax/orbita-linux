# Orbita Linux

System na bazie Arch Linuksa z własnym pulpitem: Hyprland do okien, Quickshell do paska, menu i doku. Wszystko da się zrobić myszą, a skróty są dla chętnych.

![Pulpit](obrazki/pulpit.png)

> To wczesna wersja. Sprawdzana była w maszynie wirtualnej, nie na wielu prawdziwych komputerach.

## Co jest w środku

- pasek, menu programów z wyszukiwarką, dok, panel ustawień i powiadomienia
- pliki na pulpicie
- programy KDE: Dolphin, Konsole, Kate, Okular, Gwenview, Ark, Haruna, Elisa
- animacje, które można wyłączyć jednym przełącznikiem
- instalator na dysk (UEFI i BIOS)

## Budowanie obrazu

Potrzebny jest Arch Linux z pakietem `archiso` i około 25 GB wolnego miejsca.

```sh
./zloz.sh
sudo mkarchiso -v -w praca -o gotowe iso
```

Podgląd w oknie, bez zmieniania czegokolwiek na dyskach (pakiety `qemu-desktop` i `edk2-ovmf`):

```sh
./uruchom-w-oknie.sh
```

## Pierwsze uruchomienie

Wersja z pendrive'a loguje się sama. Gdyby pytała o hasło: użytkownik `orbita`, hasło `orbita`. Po instalacji na dysku tego konta nie ma, bo zakładasz własne.

## Instalacja na dysku

Kliknij **Zainstaluj Orbitę** w doku.

**Uwaga: instalator kasuje cały wybrany dysk.** Najpierw zrób kopię danych. Instalacji obok innego systemu na tym samym dysku jeszcze nie ma.

![Instalator](obrazki/instalator.png)

## Pliki

| Folder | Zawartość |
|---|---|
| `pulpit/` | pulpit, ustawienia Hyprlanda, instalator, tapety |
| `iso/` | przepis na obraz (archiso) |

## Licencja

GPL-3.0-or-later. Przepis w `iso/` powstał na podstawie profilu `releng` z projektu [archiso](https://gitlab.archlinux.org/archlinux/archiso).
Orbita nie jest częścią Arch Linuksa ani nie jest przez niego wspierana.
