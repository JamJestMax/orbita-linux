#!/bin/bash
# kopiuje biezacy pulpit i gre do przepisu na obraz
cd "$(dirname "$0")"; D=iso/airootfs/usr
mkdir -p $D/share/orbita/tapety $D/bin
cp pulpit/instalator.qml pulpit/ustawienia.qml pulpit/jezyki.js $D/share/orbita/; cp pulpit/orbita-instaluj $D/bin/; chmod 755 $D/bin/*
cp pulpit/shell.qml pulpit/hyprland.lua pulpit/blokada.conf pulpit/bezczynnosc.conf $D/share/orbita/; cp pulpit/tapety/*.png $D/share/orbita/tapety/
# gra jest osobnym projektem, kopiujemy ja tylko, gdy lezy na tym komputerze
[ -f ~/sztormowa-talia/index.html ] && mkdir -p $D/share/talia-swiatow && cp ~/sztormowa-talia/index.html $D/share/talia-swiatow/ || true
