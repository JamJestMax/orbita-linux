# Orbita Linux

**English** · [Polski](README.pl.md)

An Arch Linux based system with its own desktop: Hyprland manages the windows, Quickshell draws the top bar, app menu and taskbar. Everything works with the mouse; shortcuts are optional. The whole system speaks English and Polish.

**[Website and interactive tour](https://jamjestmax.github.io/orbita-linux/)**

![Desktop](obrazki/desktop-en.png)

> This is an early version. It has been tested in a virtual machine, not on a range of real computers.

## What is inside

- top bar, searchable app menu, taskbar with pinning and right-click menus, settings panel, notifications
- files and folders on the desktop
- KDE apps: Dolphin, Konsole, Kate, Okular, Gwenview, Ark, Haruna, Elisa
- animations you can turn off with one switch
- English and Polish, switchable in the welcome window or the settings panel
- a graphical installer (UEFI and BIOS) with optional disk encryption

## Privacy

- **No tracking of our own.** Orbita has no telemetry and no accounts.
- **Firewall on.** Nobody on the network can open a connection to your computer.
- **Network.** Wi-Fi uses a random hardware address, different for each network. The computer name is not announced. DNS is encrypted when the network's server supports it.
- **Firefox.** Telemetry, studies and sponsored content are off. Strict tracking protection, HTTPS-only mode, DuckDuckGo and uBlock Origin are on. You can change the protection settings and the search engine, and turn the add-on off.
- **On the computer.** Memory dumps of crashed apps are not saved, and KDE apps do not keep a list of recent files. The screen locks with `Windows + L`, and after 10 minutes on an installed system.

This lowers the amount of data you leave behind. It does not make you anonymous: your internet provider and the sites you visit still see your IP address.

## Building the image

You need Arch Linux with the `archiso` package and about 25 GB of free space.

```sh
./zloz.sh
sudo mkarchiso -v -w praca -o gotowe iso
```

Preview it in a window without touching any disk (packages `qemu-desktop` and `edk2-ovmf`):

```sh
./uruchom-w-oknie.sh
```

## First start

The live version logs in by itself. If it ever asks: user `orbita`, password `orbita`. This account does not exist after installation, because you create your own.

## Installing

Click **Install Orbita** in the taskbar.

**Warning: the installer erases the whole selected disk.** Back up your data first. Installing next to another system on the same disk is not supported yet.

If you encrypt the disk, remember the password. Nobody can recover the data without it.

![Installer](obrazki/installer-en.png)

## Files

File names and code comments are in Polish. This is what they mean:

| Path | Contents |
|---|---|
| `pulpit/` | the desktop: `shell.qml` (bar, menu, taskbar), `hyprland.lua` (windows, shortcuts), `instalator.qml` and `orbita-instaluj` (installer), `tapety/` (wallpapers) |
| `pulpit/jezyki.js` | all translations |
| `iso/` | the archiso recipe for the image |
| `zloz.sh` | copies the desktop into the recipe |
| `uruchom-w-oknie.sh` | starts the image in a window |

Issues and pull requests are welcome in English or Polish.

## NVIDIA RTX

The image includes the open NVIDIA kernel modules, 32-bit libraries, video decoding, OpenCL and `prime-run` for laptops with two graphics cards. This covers RTX and GTX 16 cards or newer. Not yet tested on real NVIDIA hardware.

## License

GPL-3.0-or-later. The recipe in `iso/` is based on the `releng` profile from [archiso](https://gitlab.archlinux.org/archlinux/archiso).
Orbita is not part of Arch Linux and is not supported by it.
