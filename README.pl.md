# Orbita Linux

[English](README.md) · **Polski**

System na bazie Arch Linuksa z własnym pulpitem: Hyprland zajmuje się oknami, a Quickshell rysuje górny pasek, menu programów i pasek zadań. Wszystko da się zrobić myszą, a skróty są dla chętnych. Cały system działa po polsku i po angielsku.

**[Strona i interaktywny pokaz](https://jamjestmax.github.io/orbita-linux/)**

![Pulpit](obrazki/pulpit.png)

> To wczesna wersja. Sprawdzana była w maszynie wirtualnej, nie na wielu prawdziwych komputerach.

## Co jest w środku

- górny pasek, menu programów z wyszukiwarką, pasek zadań z przypinaniem i menu pod prawym przyciskiem, panel ustawień, powiadomienia
- pliki i foldery na pulpicie
- programy KDE: Dolphin, Konsole, Kate, Okular, Gwenview, Ark, Haruna, Elisa
- animacje, które można wyłączyć jednym przełącznikiem
- polski i angielski, do zmiany w oknie powitalnym albo w panelu ustawień
- graficzny instalator (UEFI i BIOS) z szyfrowaniem dysku dla chętnych

## Prywatność

- **Żadnego własnego śledzenia.** Orbita nie zbiera danych i nie ma kont.
- **Zapora jest włączona.** Nikt z sieci nie połączy się z Twoim komputerem.
- **Sieć.** Wi-Fi używa losowego adresu karty, innego dla każdej sieci. Nazwa komputera nie jest rozgłaszana. Zapytania DNS są szyfrowane, gdy serwer sieci to umie.
- **Firefox.** Telemetria, badania i treści sponsorowane są wyłączone. Włączone są: ścisła ochrona przed śledzeniem, tryb tylko HTTPS, DuckDuckGo i uBlock Origin. Ustawienia ochrony i wyszukiwarkę możesz zmienić, a dodatek wyłączyć.
- **Na komputerze.** Zrzuty pamięci programów po awarii nie są zapisywane, a programy KDE nie prowadzą listy ostatnich plików. Ekran blokuje `Windows + L`, a w zainstalowanym systemie także 10 minut bezczynności.

Dzięki temu zostawiasz po sobie mniej danych. Nie daje to anonimowości: dostawca internetu i odwiedzane strony nadal widzą Twój adres IP.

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

Wersja z pendrive'a loguje się sama. Gdyby pytała o hasło: użytkownik `orbita`, hasło `orbita`. Po instalacji tego konta nie ma, bo zakładasz własne.

## Instalacja

Kliknij **Zainstaluj Orbitę** na pasku zadań.

**Uwaga: instalator kasuje cały wybrany dysk.** Najpierw zrób kopię danych. Instalacji obok innego systemu na tym samym dysku jeszcze nie ma.

Jeśli szyfrujesz dysk, zapamiętaj hasło. Bez niego nikt nie odzyska danych.

![Instalator](obrazki/instalator.png)

## Pliki

| Ścieżka | Zawartość |
|---|---|
| `pulpit/` | pulpit: `shell.qml` (pasek, menu, pasek zadań), `hyprland.lua` (okna, skróty), `instalator.qml` i `orbita-instaluj` (instalator), `tapety/` |
| `pulpit/jezyki.js` | wszystkie tłumaczenia |
| `iso/` | przepis na obraz (archiso) |
| `zloz.sh` | kopiuje pulpit do przepisu |
| `uruchom-w-oknie.sh` | uruchamia obraz w oknie |

Zgłoszenia i poprawki mile widziane po polsku i po angielsku.

## NVIDIA RTX

Obraz ma otwarte moduły jądra NVIDIA, biblioteki 32-bitowe, dekodowanie wideo, OpenCL i `prime-run` dla laptopów z dwiema kartami. Obejmuje to karty RTX oraz GTX 16 i nowsze. Jeszcze nie sprawdzone na prawdziwej karcie NVIDIA.

## Licencja

GPL-3.0-or-later. Przepis w `iso/` powstał na podstawie profilu `releng` z projektu [archiso](https://gitlab.archlinux.org/archlinux/archiso).
Orbita nie jest częścią Arch Linuksa ani nie jest przez niego wspierana.
