#!/bin/bash
# Otwiera Orbite w oknie, bez zmieniania czegokolwiek na dyskach.
cd "$(dirname "$(readlink -f "$0")")"; I=${ISO:-$(ls -t gotowe/*.iso | head -1)}; V=$(mktemp); cp /usr/share/edk2/x64/OVMF_VARS.4m.fd "$V"; trap 'rm -f "$V"' EXIT
qemu-system-x86_64 -name "Orbita Linux" -enable-kvm -cpu host -smp 6 -m 6G -cdrom "$I" -boot d \
 -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd -drive if=pflash,format=raw,file="$V" \
 -device ${KARTA:-virtio-vga-gl},xres=1600,yres=900 -display ${OKNO:-gtk,gl=on,show-menubar=off,zoom-to-fit=on} \
 -audiodev pipewire,id=a -device intel-hda -device hda-duplex,audiodev=a -device virtio-tablet -nic user,model=virtio-net-pci "$@"
