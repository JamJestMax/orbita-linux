//@ pragma UseQApplication
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Services.Notifications
import Quickshell.Networking
import Quickshell.Bluetooth
import Qt.labs.folderlistmodel
import "jezyki.js" as Jezyki

ShellRoot {
  id: o
  readonly property color noc: "#e6121639"
  readonly property color noc2: "#1f2654"
  readonly property color jasny: "#f4efe0"
  readonly property color cichy: "#aeb5dd"
  readonly property color slonce: "#ffd75e"
  readonly property color koral: "#ea4452"
  property bool menu: false
  readonly property var ukryte: ["lftp", "vim", "stoken-gui", "stoken-gui-small", "qv4l2", "qvidcap", "xfce4-about", "avahi-discover", "bssh", "bvnc"]
  property bool panel: false
  property bool pomoc: false
  readonly property var okno: Hyprland.activeToplevel && Hyprland.activeToplevel.activated ? Hyprland.activeToplevel : null
  readonly property var glosnik: Pipewire.defaultAudioSink
  readonly property var bateria: UPower.displayDevice
  readonly property var mikrofon: Pipewire.defaultAudioSource
  // siec i bluetooth
  readonly property var karty: Networking.devices.values
  readonly property var wifi: karty.find(d => d.type === DeviceType.Wifi && d.mode !== WifiDeviceMode.AccessPoint) ?? null
  readonly property var kabel: karty.find(d => d.type === DeviceType.Wired && d.connected) ?? null
  readonly property var siecWifi: wifi?.networks.values.find(n => n.connected) ?? null
  readonly property bool jestSiec: !!kabel || !!siecWifi
  readonly property var bt: Bluetooth.defaultAdapter
  readonly property var ikony: ({
    klodka: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
    menu: '<circle cx="12" cy="12" r="5" fill="C" stroke="none"/><ellipse cx="12" cy="12" rx="11" ry="4" transform="rotate(-25 12 12)"/>',
    mini: '<path d="M6 17h12"/>', maks: '<rect x="6" y="6" width="12" height="12" rx="2"/>', x: '<path d="M7 7l10 10M17 7L7 17"/>',
    glos: '<path d="M4 10v4h4l5 4V6L8 10z" fill="C"/><path d="M16 9q3 3 0 6M18.500 6.500q5 5.500 0 11"/>', cisza: '<path d="M4 10v4h4l5 4V6L8 10z" fill="C"/><path d="M17 9l5 6M22 9l-5 6"/>',
    siec: '<path d="M3 10q9-8 18 0M6.500 13.500q5.500-5 11 0"/><circle cx="12" cy="17.500" r="1.600" fill="C"/>', bat: '<rect x="3" y="8" width="16" height="9" rx="2"/><path d="M21.500 11v3"/>',
    mik: '<rect x="9" y="3" width="6" height="11" rx="3" fill="C"/><path d="M5.500 11a6.500 6.500 0 0 0 13 0M12 17.500V21"/>', mikcisza: '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5.500 11a6.500 6.500 0 0 0 13 0M12 17.500V21M4 3l16 18"/>',
    slonko: '<circle cx="12" cy="12" r="4" fill="C"/><path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.600 5.600l1.400 1.400M17 17l1.400 1.400M18.400 5.600L17 7M7 17l-1.400 1.400"/>',
    bt: '<path d="M7 7.500l10 9-5 4.500V3l5 4.500-10 9"/>', kabel: '<rect x="8" y="3" width="8" height="7" rx="1.500"/><path d="M12 10v5M5 21v-3a3 3 0 0 1 3-3h8a3 3 0 0 1 3 3v3"/>',
    suwaki: '<path d="M4 8h16M4 16h16"/><circle cx="15" cy="8" r="2.800" fill="C"/><circle cx="9" cy="16" r="2.800" fill="C"/>', ptak: '<path d="M5 12.500l4.500 4.500L19 7.500"/>',
    moc: '<path d="M12 4v8M7 7a7 7 0 1 0 10 0"/>', restart: '<path d="M19 12a7 7 0 1 1-2-5M18 3v5h-5"/>', wyjdz: '<path d="M10 5H5v14h5M14 8l4 4-4 4M18 12H9"/>', klodka: '<rect x="6" y="11" width="12" height="8" rx="2"/><path d="M8.500 11V8a3.500 3.500 0 0 1 7 0v3"/>',
    obok: '<rect x="4" y="5" width="7" height="14" rx="1.500"/><rect x="13" y="5" width="7" height="6" rx="1.500"/><rect x="13" y="13" width="7" height="6" rx="1.500"/>', pyt: '<path d="M9 9a3 3 0 1 1 4 3q-1 .5-1 2"/><circle cx="12" cy="17.500" r=".6" fill="C"/>' })
  function ic(n, c) { return "data:image/svg+xml;utf8," + encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="C" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${ikony[n]}</svg>`.replace(/"C"/g, `"${c || '#f4efe0'}"`)) }
  function wpis(t) { const id = t?.wayland?.appId ?? ""; return id ? DesktopEntries.heuristicLookup(id) : null }
  function ikona(n) { return (n && Quickshell.iconPath(n, true)) || Quickshell.iconPath("application-x-executable", true) || ic("menu", "#ffd75e") }
  function hy(s) { Hyprland.dispatch(s) }
  function adr(t) { return `"address:0x${t.address}"` }
  function schowaj(t) { if (t) hy(`hl.dsp.window.move({ workspace = "special:schowane", follow = false, window = ${adr(t)} })`) }
  function pokaz(t) {
    if (t.workspace && t.workspace.name.startsWith("special")) hy(`hl.dsp.window.move({ workspace = ${Hyprland.focusedWorkspace?.id ?? 1}, follow = false, window = ${adr(t)} })`)
    hy(`hl.dsp.focus({ window = ${adr(t)} })`); hy(`hl.dsp.window.alter_zorder({ mode = "top", window = ${adr(t)} })`)
  }
  // pasek: klucz to id programu, a dla okien bez wpisu w menu "?" i klasa okna
  property var menuPaska: null
  readonly property var okna: Hyprland.toplevels.values.filter(t => t.wayland)
  function klucz(t) { return wpis(t)?.id ?? "?" + (t.wayland?.appId ?? "") }
  function program(k) { return DesktopEntries.applications.values.find(e => e.id === k) ?? null }
  function oknaProgramu(k) { return okna.filter(t => klucz(t) === k) }
  readonly property var przypiete: ust.przypiete.filter((k, i, a) => program(k) && a.indexOf(k) === i)
  readonly property var pasek: { const w = przypiete.slice(); for (const t of okna) { const k = klucz(t); if (!w.includes(k)) w.push(k) } return w }
  readonly property string pierwszyNieprzypiety: pasek[przypiete.length] ?? ""
  function przypnij(k) { ust.przypiete = przypiete.includes(k) ? ust.przypiete.filter(x => x !== k) : [...ust.przypiete, k] }
  function klikPaska(k) {
    const w = oknaProgramu(k); if (!w.length) return start(program(k))
    const i = w.indexOf(okno)
    if (w.length === 1) i === 0 ? schowaj(w[0]) : pokaz(w[0]); else pokaz(w[(i + 1) % w.length])
  }
  function wOknie(t, co) { pokaz(t); hy(co) }
  function uruchom(k) { Quickshell.execDetached(k); menu = false; panel = false }
  readonly property string nowyFolder: "cd \"$(xdg-user-dir DESKTOP)\" && n='Nowy folder'; i=2; while [ -e \"$n\" ]; do n=\"Nowy folder $i\"; i=$((i+1)); done; mkdir \"$n\"".replace(/Nowy folder/g, tl("Nowy folder"))
  // jezyk: wybrany w Orbicie, a jak nie, to jezyk systemu
  readonly property string jezyk: ust.jezyk || ((Quickshell.env("LANG") ?? "pl").startsWith("pl") ? "pl" : "en")
  function tl(s) { return jezyk === "en" ? Jezyki.en[s] ?? s : s }
  function ustaw(k, w) {
    if (k === "tapeta" && ["orbita", "zachod", "szmaragd"].includes(w)) ust.tapeta = w
    else if (k === "obok") { ust.obok = w === "true"; Quickshell.execDetached(["hyprctl", "eval", `orbita_obok(${ust.obok})`]) }
    else if (k === "animacje") { ust.animacje = w === "true"; Quickshell.execDetached(["hyprctl", "eval", `hl.config({ animations = { enabled = ${ust.animacje} } })`]) }
    else if (k === "jezyk" && ["pl", "en"].includes(w)) ustawJezyk(w)
  }
  function ustawienia() { panel = false; Quickshell.execDetached(["qs", "-p", Quickshell.shellPath("ustawienia.qml")]) }
  function ustawJezyk(j) {
    if (j === jezyk) return
    ust.jezyk = j
    Quickshell.execDetached(["orbita-jezyk", j])
  }
  // uruchamianie z komunikatem, gdy program sie nie otworzy
  function start(e) { Quickshell.execDetached({ command: ["orbita-otworz", e.name].concat(e.runInTerminal ? ["konsole", "-e"] : [], e.command), workingDirectory: e.workingDirectory || Quickshell.env("HOME") }) }
  function otworz(plik, nazwa) { Quickshell.execDetached(["orbita-otworz", nazwa, "kioclient", "exec", "" + plik]) }
  onMenuChanged: if (menu) { panel = false; pomoc = false }
  onPanelChanged: if (panel) menu = false
  onOknoChanged: if (okno) pomoc = false

  PwObjectTracker { objects: [o.glosnik, o.mikrofon] }
  FileView {
    path: Quickshell.env("HOME") + "/.config/orbita.json"; blockLoading: true; printErrors: false
    onAdapterUpdated: writeAdapter()
    JsonAdapter { id: ust; property string tapeta: "orbita"; property string jezyk: ""; property bool obok: false; property bool animacje: true; property bool powitanie: true; property list<string> przypiete: ["orbita-instalator", "firefox", "org.kde.dolphin", "org.kde.konsole", "org.kde.kate", "talia-swiatow"] }
  }
  Component.onCompleted: { pomoc = ust.powitanie; if (ust.obok) Quickshell.execDetached(["hyprctl", "eval", "orbita_obok(true)"]); if (!ust.animacje) Quickshell.execDetached(["hyprctl", "eval", "hl.config({ animations = { enabled = false } })"]) }
  IpcHandler {
    target: "orbita"
    function menu(): void { o.menu = !o.menu }
    function panel(): void { o.panel = !o.panel }
    function pomoc(): void { o.pomoc = !o.pomoc }
    function schowaj(): void { o.schowaj(o.okno) }
    function ustawienia(): void { o.ustawienia() }
    function ustaw(k: string, w: string): void { o.ustaw(k, w) }
  }
  SystemClock { id: zegar; precision: SystemClock.Minutes }
  Process { id: gdzie; running: true; command: ["xdg-user-dir", "DESKTOP"]; stdout: StdioCollector { onStreamFinished: pliki.folder = "file://" + text.trim() } }
  FolderListModel { id: pliki; showDirsFirst: true; sortField: FolderListModel.Name }
  function ikonaPliku(n, dir, url) {
    if (dir) return ikona("folder"); const r = n.split(".").pop().toLowerCase()
    if (["png", "jpg", "jpeg", "webp", "gif", "svg"].includes(r)) return url
    if (r === "desktop") { const e = DesktopEntries.applications.values.find(e => e.id === n.slice(0, -8)); return ikona(e?.icon) }
    return ikona({ pdf: "application-pdf", zip: "application-zip", "7z": "application-zip", rar: "application-zip", mp3: "audio-x-generic", flac: "audio-x-generic", ogg: "audio-x-generic", mp4: "video-x-generic", mkv: "video-x-generic", webm: "video-x-generic", html: "text-html", sh: "text-x-script" }[r] ?? "text-x-generic")
  }

  component Tekst: Text { color: o.jasny; font.family: "Inter, Noto Sans"; font.pixelSize: 14; elide: Text.ElideRight }
  component Znak: Image { property string n; property color c: o.jasny; source: o.ic(n, "" + c); sourceSize: Qt.size(48, 48); width: 20; height: 20 }
  component Guzik: Rectangle {
    id: g; property string n; property string napis; property color kolor: "transparent"; property color najazd: "#33ffffff"; property color znak: o.jasny; signal klik()
    implicitWidth: r.implicitWidth + (napis ? 26 : 14); implicitHeight: 34; radius: 9; color: m.containsMouse ? najazd : kolor
    Behavior on color { ColorAnimation { duration: 110 } }
    Row { id: r; anchors.centerIn: parent; spacing: 8
      Znak { visible: g.n; n: g.n || "x"; c: g.znak; anchors.verticalCenter: parent.verticalCenter }
      Tekst { visible: g.napis; text: g.napis; color: g.znak; font.weight: 600; anchors.verticalCenter: parent.verticalCenter } }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: g.klik() }
  }

  Variants { model: Quickshell.screens
    Scope { id: ek; required property var modelData
      PanelWindow { screen: ek.modelData; WlrLayershell.layer: WlrLayer.Background; WlrLayershell.namespace: "orbita-tapeta"; exclusionMode: ExclusionMode.Ignore; anchors { top: true; bottom: true; left: true; right: true }
        color: "#0b0f2b"
        Image { anchors.fill: parent; source: Qt.resolvedUrl("tapety/" + ust.tapeta + ".png"); fillMode: Image.PreserveAspectCrop; asynchronous: true }
        Item { id: niebo; anchors.fill: parent; readonly property bool zyje: ust.animacje && !(Hyprland.focusedWorkspace?.hasFullscreen ?? false)
          Repeater { model: 22; Rectangle { id: gw; required property int index; readonly property real s: 2 + index % 3; x: ((index * 379 + 90) % 1000) / 1000 * niebo.width; y: ((index * 211 + 60) % 560) / 1000 * niebo.height; width: s; height: s; radius: s; color: "#fff6d8"; opacity: .15
              SequentialAnimation on opacity { running: niebo.zyje; loops: Animation.Infinite; PauseAnimation { duration: 400 * (gw.index % 9) } NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine } NumberAnimation { to: .15; duration: 1300; easing.type: Easing.InOutSine } PauseAnimation { duration: 1500 } } } }
          Rectangle { id: spada; width: 170; height: 3; radius: 2; rotation: 24; opacity: 0; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#00ffffff" } GradientStop { position: 1; color: "#fff6d8" } }
            ParallelAnimation { id: lot; NumberAnimation { target: spada; property: "x"; from: spada.sx; to: spada.sx + 620; duration: 950 } NumberAnimation { target: spada; property: "y"; from: spada.sy; to: spada.sy + 276; duration: 950 }
              SequentialAnimation { NumberAnimation { target: spada; property: "opacity"; to: 1; duration: 180 } PauseAnimation { duration: 380 } NumberAnimation { target: spada; property: "opacity"; to: 0; duration: 390 } } }
            property real sx: 0; property real sy: 0 }
          Timer { interval: 14000; repeat: true; running: niebo.zyje; onTriggered: { spada.sx = Math.random() * niebo.width * .6; spada.sy = 60 + Math.random() * niebo.height * .25; interval = 9000 + Math.random() * 16000; lot.restart() } } }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
          onClicked: e => { o.menu = false; o.panel = false; siat.wybrany = ""; if (e.button === Qt.RightButton) mp.otworz(e.x, e.y, "", ""); else mp.visible = false } }
        DropArea { id: upusc; anchors.fill: parent; keys: ["text/uri-list"]
          onDropped: d => { for (const u of d.urls) Quickshell.execDetached(["orbita-otworz", o.tl("kopiowanie na pulpit"), "kioclient", "copy", "" + u, "" + pliki.folder]); d.accept(Qt.CopyAction) }
          Rectangle { anchors.fill: parent; visible: upusc.containsDrag; color: "#1affd75e"; border { width: 4; color: o.slonce } } }
        GridView { id: siat; property string wybrany: ""; anchors { fill: parent; topMargin: 60; bottomMargin: 84; leftMargin: 14; rightMargin: 14 } flow: GridView.FlowTopToBottom; cellWidth: 112; cellHeight: 112; interactive: false; model: pliki
          delegate: Rectangle { id: pl; required property string fileName; required property bool fileIsDir; required property url fileUrl; readonly property string podpis: fileName.endsWith(".desktop") ? (DesktopEntries.applications.values.find(e => e.id === fileName.slice(0, -8))?.name ?? fileName) : fileName
            width: 104; height: 106; radius: 12; color: siat.wybrany === fileName ? "#4dffd75e" : pm.containsMouse ? "#26ffffff" : "transparent"
            Image { anchors.horizontalCenter: parent.horizontalCenter; y: 8; width: 54; height: 54; sourceSize: Qt.size(108, 108); fillMode: Image.PreserveAspectFit; asynchronous: true; source: o.ikonaPliku(pl.fileName, pl.fileIsDir, pl.fileUrl) }
            Tekst { anchors { left: parent.left; right: parent.right; margins: 4 } y: 66; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; maximumLineCount: 2; font.pixelSize: 13; style: Text.Outline; styleColor: "#99000000"; text: pl.podpis }
            MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
              onClicked: e => { siat.wybrany = pl.fileName; if (e.button === Qt.RightButton) { const p = mapToItem(mp.parent, e.x, e.y); mp.otworz(p.x, p.y, "" + pl.fileUrl, pl.podpis) } else mp.visible = false }
              onDoubleClicked: o.otworz(pl.fileUrl, pl.podpis) } } }
        Rectangle { id: mp; property string plik; property string nazwa; visible: false; width: 230; height: mk.implicitHeight + 12; radius: 12; color: "#f8121639"; border.color: "#3dffffff"
          function otworz(mx, my, p, n) { plik = p; nazwa = n; x = Math.min(mx, parent.width - width - 8); y = Math.min(my, parent.height - height - 8); visible = true }
          Column { id: mk; anchors { left: parent.left; right: parent.right; top: parent.top; margins: 6 }
            Repeater { model: mp.plik ? [[o.tl("Otwórz"), () => o.otworz(mp.plik, mp.nazwa)], [o.tl("Przenieś do kosza"), () => Quickshell.execDetached(["orbita-otworz", o.tl("kosz"), "kioclient", "move", mp.plik, "trash:/"])]]
                : [[o.tl("Nowy folder"), () => Quickshell.execDetached(["sh", "-c", o.nowyFolder])], [o.tl("Otwórz w Dolphinie"), () => o.otworz(pliki.folder, o.tl("Pulpit"))], [o.tl("Zmień tapetę"), () => o.ustawienia()]]
              Rectangle { id: pz; required property var modelData; width: mk.width; height: 38; radius: 8; color: zm.containsMouse ? "#33ffffff" : "transparent"
                Tekst { x: 12; anchors.verticalCenter: parent.verticalCenter; text: pz.modelData[0] }
                MouseArea { id: zm; anchors.fill: parent; hoverEnabled: true; onClicked: { mp.visible = false; pz.modelData[1]() } } } } } } }

      // ---- gorny pasek ----
      PanelWindow { screen: ek.modelData; WlrLayershell.namespace: "orbita-pasek"; anchors { top: true; left: true; right: true } implicitHeight: 44; color: o.noc
        RowLayout { anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; spacing: 4
          Guzik { n: "menu"; napis: o.tl("Programy"); znak: o.menu ? "#121639" : o.slonce; kolor: o.menu ? o.slonce : "transparent"; najazd: o.menu ? o.slonce : "#33ffffff"; onKlik: o.menu = !o.menu }
          Item { width: 8 }
          Repeater { model: 4
            Guzik { required property int index; readonly property bool tu: Hyprland.focusedWorkspace?.id === index + 1; readonly property bool sa: Hyprland.workspaces.values.some(w => w.id === index + 1)
              napis: index + 1; implicitWidth: 32; kolor: tu ? "#3dffffff" : "transparent"; znak: tu ? o.slonce : sa ? o.jasny : "#6d76ab"; onKlik: o.hy(`hl.dsp.focus({ workspace = ${index + 1} })`) } }
          Item { Layout.fillWidth: true }
          Rectangle { visible: !!o.okno; implicitHeight: 34; radius: 9; color: "#24ffffff"; Layout.fillWidth: true; Layout.minimumWidth: 130; Layout.maximumWidth: Math.min(620, tyt.implicitWidth + 132)
            MouseArea { id: tm; anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: e => o.menuPaska = { klucz: o.klucz(o.okno), ekran: ek.modelData, x: tm.mapToItem(null, e.x, 0).x, gora: true, okno: o.okno } }
            Tekst { id: tyt; anchors { left: parent.left; leftMargin: 14; right: ste.left; rightMargin: 6; verticalCenter: parent.verticalCenter } text: o.okno?.title ?? ""; font.weight: 600 }
            Row { id: ste; anchors { right: parent.right; verticalCenter: parent.verticalCenter }
              Guzik { n: "mini"; onKlik: o.schowaj(o.okno) }
              Guzik { n: "maks"; onKlik: o.hy('hl.dsp.window.fullscreen({ mode = "maximized" })') }
              Guzik { n: "x"; najazd: o.koral; onKlik: o.hy("hl.dsp.window.close()") } } }
          Item { Layout.fillWidth: true }
          Guzik { n: o.kabel && !o.siecWifi ? "kabel" : "siec"; znak: o.jestSiec ? o.jasny : "#6d76ab"; onKlik: o.panel = !o.panel }
          Guzik { n: o.glosnik?.audio?.muted ? "cisza" : "glos"; napis: o.glosnik?.audio ? Math.round(o.glosnik.audio.volume * 100) + "%" : ""; onKlik: o.panel = !o.panel }
          Guzik { visible: o.bateria?.isLaptopBattery ?? false; n: "bat"; napis: Math.round((o.bateria?.percentage ?? 0) * 100) + "%"; onKlik: o.panel = !o.panel }
          Guzik { napis: Qt.locale(o.jezyk === "en" ? "en_US" : "pl_PL").toString(zegar.date, "ddd d MMM   HH:mm"); onKlik: o.panel = !o.panel }
        }
      }

      // ---- dok ----
      PanelWindow { id: dok; screen: ek.modelData; WlrLayershell.namespace: "orbita-dok"; visible: o.pasek.length > 0; anchors.bottom: true; margins.bottom: 8; implicitWidth: rz.implicitWidth + 20; implicitHeight: 64; color: "transparent"
        Rectangle { anchors.fill: parent; radius: 18; color: o.noc; border.color: "#2effffff" }
        ScriptModel { id: rzad; values: o.pasek }
        Row { id: rz; anchors.centerIn: parent; spacing: 6
          Repeater { model: rzad
            Row { id: mj; required property string modelData; spacing: 6; readonly property var w: o.program(modelData); readonly property var okna: o.oknaProgramu(modelData)
              Rectangle { visible: mj.modelData === o.pierwszyNieprzypiety && mj.modelData !== o.pasek[0]; width: 2; height: 36; radius: 1; color: "#33ffffff"; anchors.verticalCenter: parent.verticalCenter }
              Kafel { id: kf; ikona: mj.w?.icon ?? mj.modelData.replace(/^\?/, ""); nazwa: mj.okna.length === 1 ? mj.okna[0].title : mj.w?.name ?? mj.okna[0]?.title ?? ""; ile: mj.okna.length; otwarte: ile > 0; czynne: mj.okna.includes(o.okno)
                onLewy: o.klikPaska(mj.modelData); onSrodek: { const t = mj.okna.includes(o.okno) ? o.okno : mj.okna[0]; if (t) t.wayland.close() }
                onPrawy: o.menuPaska = { klucz: mj.modelData, ekran: ek.modelData, x: (ek.modelData.width - dok.width) / 2 + kf.mapToItem(null, kf.width / 2, 0).x, gora: false, okno: null } } } } }
      }

      // ---- powiadomienia ----
      PanelWindow { screen: ek.modelData; visible: pow.trackedNotifications.values.length > 0; WlrLayershell.namespace: "orbita-powiadomienia"; anchors { top: true; right: true } margins { top: 10; right: 12 } implicitWidth: 360; implicitHeight: Math.max(1, kol.implicitHeight); color: "transparent"; exclusionMode: ExclusionMode.Normal
        Column { id: kol; width: parent.width; spacing: 8
          Repeater { model: pow.trackedNotifications
            Rectangle { id: pw; required property var modelData; transform: Translate { id: pwt } NumberAnimation { target: pwt; property: "x"; from: 380; to: 0; duration: 340; easing.type: Easing.OutCubic; running: ust.animacje } width: 360; height: tr.implicitHeight + 26; radius: 14; color: "#f4121639"; border.color: "#44ffd75e"
              Column { id: tr; anchors { left: parent.left; right: parent.right; margins: 16; verticalCenter: parent.verticalCenter } spacing: 3
                Tekst { width: parent.width - 30; text: pw.modelData.summary; font.weight: 700; color: o.slonce }
                Tekst { width: parent.width; text: pw.modelData.body; wrapMode: Text.Wrap; maximumLineCount: 4; visible: text } }
              Guzik { n: "x"; anchors { right: parent.right; top: parent.top; margins: 4 } onKlik: pw.modelData.dismiss() }
              Timer { interval: 7000; running: true; onTriggered: pw.modelData.expire() } } } } }
    } }
  NotificationServer { id: pow; bodySupported: true; onNotification: n => n.tracked = true }

  component Kafel: Rectangle { id: k; property string ikona; property string nazwa; property bool otwarte: false; property bool czynne: false; property int ile: 0; signal lewy(); signal srodek(); signal prawy()
    width: 48; height: 48; radius: 12; color: czynne ? "#3dffffff" : mm.containsMouse ? "#26ffffff" : "transparent"
    Image { anchors.centerIn: parent; width: 34; height: 34; sourceSize: Qt.size(68, 68); source: o.ikona(k.ikona); scale: mm.containsMouse ? 1.18 : 1; Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } } transform: Translate { id: skok }
      SequentialAnimation { id: hop; loops: 3; NumberAnimation { target: skok; property: "y"; to: -9; duration: 150; easing.type: Easing.OutQuad } NumberAnimation { target: skok; property: "y"; to: 0; duration: 210; easing.type: Easing.OutBounce } } }
    Row { visible: k.otwarte; spacing: 3; anchors { bottom: parent.bottom; bottomMargin: 1; horizontalCenter: parent.horizontalCenter }
      Repeater { model: Math.min(3, k.ile); Rectangle { required property int index; width: k.czynne && index === 0 ? 18 : 6; height: 4; radius: 2; color: o.slonce; Behavior on width { NumberAnimation { duration: 140 } } } } }
    MouseArea { id: mm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton; onClicked: e => { if (e.button === Qt.MiddleButton) k.srodek(); else if (e.button === Qt.RightButton) k.prawy(); else { if (!k.otwarte && ust.animacje) hop.restart(); k.lewy() } } }
    ToolTip.visible: mm.containsMouse && k.nazwa; ToolTip.text: k.nazwa; ToolTip.delay: 500 }

  // ---- menu pod prawym przyciskiem na pasku ----
  LazyLoader { active: !!o.menuPaska
    PanelWindow { id: mo; screen: o.menuPaska?.ekran ?? null; WlrLayershell.namespace: "orbita-menu"; WlrLayershell.layer: WlrLayer.Overlay; WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive; exclusionMode: ExclusionMode.Ignore; anchors { top: true; bottom: true; left: true; right: true } color: "transparent"
      readonly property var m: o.menuPaska ?? ({ klucz: "", x: 0, gora: false, okno: null })
      readonly property var w: o.program(m.klucz)
      readonly property var okna: o.oknaProgramu(m.klucz)
      readonly property var t: m.okno && okna.includes(m.okno) ? m.okno : okna.length === 1 ? okna[0] : null
      readonly property bool schowane: !!t?.workspace?.name.startsWith("special")
      function zrob(f) { o.menuPaska = null; f() }
      readonly property var pozycje: {
        const p = [], T = t, W = w, K = m.klucz, O = okna.slice()
        if (T) {
          p.push(schowane || T !== o.okno ? [o.tl("Pokaż okno"), () => o.pokaz(T)] : [o.tl("Schowaj okno"), () => o.schowaj(T)])
          p.push([o.tl("Powiększ lub przywróć"), () => o.wOknie(T, 'hl.dsp.window.fullscreen({ mode = "maximized" })')])
        } else for (const x of O) p.push([x.title || o.tl("Okno"), () => o.pokaz(x)])
        if (W) p.push([O.length ? o.tl("Nowe okno") : o.tl("Otwórz"), () => o.start(W)])
        if (W) p.push([o.przypiete.includes(K) ? o.tl("Odepnij od paska") : o.tl("Przypnij do paska"), () => o.przypnij(K)])
        if (T) p.push([o.tl("Zamknij okno"), () => T.wayland.close(), true]); else if (O.length) p.push([o.tl("Zamknij wszystkie okna"), () => O.forEach(x => x.wayland.close()), true])
        return p
      }
      MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: o.menuPaska = null }
      Rectangle { id: mr; width: 270; height: mc.implicitHeight + 16; radius: 14; color: "#fa121639"; border.color: "#3dffffff"; x: Math.max(8, Math.min(mo.m.x - width / 2, mo.width - width - 8)); y: mo.m.gora ? 50 : mo.height - height - 82
        focus: true; Keys.onEscapePressed: o.menuPaska = null
        transformOrigin: mo.m.gora ? Item.Top : Item.Bottom; Component.onCompleted: if (ust.animacje) ma.start()
        ParallelAnimation { id: ma; NumberAnimation { target: mr; property: "scale"; from: .88; to: 1; duration: 190; easing.type: Easing.OutBack } NumberAnimation { target: mr; property: "opacity"; from: 0; to: 1; duration: 110 } }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        Column { id: mc; anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
          Tekst { width: parent.width; height: 32; leftPadding: 10; verticalAlignment: Text.AlignVCenter; text: mo.w?.name ?? mo.t?.title ?? ""; color: o.slonce; font.weight: 700 }
          Repeater { model: mo.pozycje
            Rectangle { id: po; required property var modelData; width: mc.width; height: 38; radius: 9; color: !pm.containsMouse ? "transparent" : modelData[2] ? o.koral : "#33ffffff"
              Tekst { anchors { left: parent.left; right: parent.right; margins: 10; verticalCenter: parent.verticalCenter } text: po.modelData[0] }
              MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: mo.zrob(po.modelData[1]) } } }
          Item { visible: !!mo.t; width: mc.width; height: 46
            Tekst { x: 10; anchors.verticalCenter: parent.verticalCenter; text: o.tl("Na pulpit"); width: 90 }
            Row { anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: 4
              Repeater { model: 4; Guzik { required property int index; readonly property bool tu: mo.t?.workspace?.id === index + 1; napis: index + 1; implicitWidth: 34; znak: tu ? o.slonce : o.jasny; kolor: tu ? "#3dffffff" : "#1fffffff"
                  onKlik: { const T = mo.t; mo.zrob(() => o.hy(`hl.dsp.window.move({ workspace = ${index + 1}, follow = false, window = ${o.adr(T)} })`)) } } } } } } } } }

  // ---- menu programow ----
  LazyLoader { active: o.menu
    PanelWindow { WlrLayershell.namespace: "orbita-menu"; WlrLayershell.layer: WlrLayer.Overlay; WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive; anchors { top: true; bottom: true; left: true; right: true } exclusionMode: ExclusionMode.Normal; color: "transparent"
      MouseArea { anchors.fill: parent; onClicked: o.menu = false }
      Rectangle { id: mnr; x: 10; y: 10; transformOrigin: Item.TopLeft; Component.onCompleted: if (ust.animacje) mna.start(); ParallelAnimation { id: mna; NumberAnimation { target: mnr; property: "scale"; from: .86; to: 1; duration: 260; easing.type: Easing.OutBack; easing.overshoot: 1.1 } NumberAnimation { target: mnr; property: "opacity"; from: 0; to: 1; duration: 150 } } width: 680; height: Math.min(620, parent.height - 20); radius: 18; color: "#f2121639"; border.color: "#2effffff"
        MouseArea { anchors.fill: parent }
        ColumnLayout { anchors.fill: parent; anchors.margins: 20; spacing: 14
          TextField { id: szuk; Layout.fillWidth: true; implicitHeight: 48; leftPadding: 18; focus: true; placeholderText: o.tl("Czego szukasz?"); color: o.jasny; placeholderTextColor: "#8e97cc"; font.pixelSize: 17; background: Rectangle { radius: 12; color: o.noc2; border.width: 2; border.color: o.slonce }
            Component.onCompleted: forceActiveFocus(); onTextChanged: siatka.currentIndex = 0
            Keys.onEscapePressed: o.menu = false; Keys.onReturnPressed: siatka.start(); Keys.onEnterPressed: siatka.start()
            Keys.onDownPressed: siatka.moveCurrentIndexDown(); Keys.onUpPressed: siatka.moveCurrentIndexUp(); Keys.onTabPressed: siatka.moveCurrentIndexRight() }
          GridView { id: siatka; Layout.fillWidth: true; Layout.fillHeight: true; clip: true; cellWidth: Math.floor(width / 5); cellHeight: 116; ScrollBar.vertical: ScrollBar {}
            function norm(s) { return (s || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/ł/g, "l") }
            function start() { const e = model[currentIndex]; if (e) { o.start(e); o.menu = false } }
            model: { const q = norm(szuk.text); return DesktopEntries.applications.values.filter(e => !e.noDisplay && !o.ukryte.includes(e.id) && (!q || norm([e.name, e.id, e.genericName, e.comment, (e.keywords || []).join(" ")].join(" ")).includes(q))).sort((a, b) => (norm(b.name).startsWith(q) - norm(a.name).startsWith(q)) || a.name.localeCompare(b.name)) }
            delegate: Rectangle { id: kf; required property var modelData; required property int index; width: siatka.cellWidth - 6; height: 110; radius: 14; color: GridView.isCurrentItem && szuk.text ? "#40ffd75e" : ma.containsMouse ? "#26ffffff" : "transparent"
              Image { anchors.horizontalCenter: parent.horizontalCenter; y: 13; width: 48; height: 48; sourceSize: Qt.size(96, 96); source: o.ikona(kf.modelData.icon) }
              Tekst { anchors { left: parent.left; right: parent.right; margins: 6 } y: 68; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; maximumLineCount: 2; font.pixelSize: 13; text: kf.modelData.name }
              MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { siatka.currentIndex = kf.index; siatka.start() } } }
            Tekst { visible: !siatka.count; anchors.centerIn: parent; text: o.tl("Nic nie znalazłem"); color: o.cichy; font.pixelSize: 16 } }
          RowLayout { Layout.fillWidth: true
            Guzik { n: "pyt"; napis: o.tl("Pomoc"); onKlik: { o.menu = false; o.pomoc = true } }
            Item { Layout.fillWidth: true }
            Guzik { n: "klodka"; napis: o.tl("Zablokuj"); onKlik: o.uruchom(["orbita-blokada"]) }
            Guzik { n: "wyjdz"; napis: o.tl("Wyloguj"); onKlik: o.hy("hl.dsp.exit()") }
            Guzik { n: "restart"; napis: o.tl("Uruchom ponownie"); onKlik: o.uruchom(["systemctl", "reboot"]) }
            Guzik { n: "moc"; napis: o.tl("Wyłącz"); kolor: o.koral; najazd: "#ff6572"; onKlik: o.uruchom(["systemctl", "poweroff"]) } } } } } }

  // ---- panel ustawien ----
  LazyLoader { active: o.panel
    PanelWindow { WlrLayershell.namespace: "orbita-panel"; WlrLayershell.layer: WlrLayer.Overlay; WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand; anchors { top: true; bottom: true; left: true; right: true } color: "transparent"
      MouseArea { anchors.fill: parent; onClicked: o.panel = false }
      Rectangle { id: pnr; transform: Translate { id: pnt } Component.onCompleted: if (ust.animacje) pna.start(); ParallelAnimation { id: pna; NumberAnimation { target: pnt; property: "x"; from: 400; to: 0; duration: 320; easing.type: Easing.OutCubic } NumberAnimation { target: pnr; property: "opacity"; from: 0; to: 1; duration: 200 } } anchors { right: parent.right; top: parent.top; margins: 10 } width: 380; height: sr.implicitHeight + 44; radius: 18; color: "#f2121639"; border.color: "#2effffff"
        MouseArea { anchors.fill: parent }
        ColumnLayout { id: sr; anchors { left: parent.left; right: parent.right; top: parent.top; margins: 22 } spacing: 16
          Column { Tekst { text: Qt.locale(o.jezyk === "en" ? "en_US" : "pl_PL").toString(zegar.date, "HH:mm"); font.pixelSize: 44; font.weight: 700 }
            Tekst { text: Qt.locale(o.jezyk === "en" ? "en_US" : "pl_PL").toString(zegar.date, "dddd, d MMMM yyyy"); color: o.cichy; font.pixelSize: 15 } }
          Suwak { visible: !!o.glosnik?.audio; n: o.glosnik?.audio?.muted ? "cisza" : "glos"; ile: o.glosnik?.audio?.volume ?? 0; onZmiana: v => o.glosnik.audio.volume = v; onZnaczek: o.glosnik.audio.muted = !o.glosnik.audio.muted }
          Suwak { visible: !!o.mikrofon?.audio; n: o.mikrofon?.audio?.muted ? "mikcisza" : "mik"; ile: o.mikrofon?.audio?.volume ?? 0; onZmiana: v => o.mikrofon.audio.volume = v; onZnaczek: o.mikrofon.audio.muted = !o.mikrofon.audio.muted }
          Suwak { id: jas; visible: maks > 0; property real maks: 0; n: "slonko"; onZmiana: v => { ile = Math.max(.02, v); jasUst.restart() }
            Process { running: true; command: ["brightnessctl", "-m", "-c", "backlight"]; stdout: StdioCollector { onStreamFinished: { const m = text.split("\n")[0].split(","); if (m.length > 4) { jas.ile = m[2] / m[4]; jas.maks = +m[4] } } } }
            Timer { id: jasUst; interval: 40; onTriggered: Quickshell.execDetached(["brightnessctl", "-q", "-c", "backlight", "set", Math.round(jas.ile * 100) + "%"]) } }

          // internet
          Wiersz { n: o.kabel ? "kabel" : "siec"; tytul: "Internet"; przelacznik: !!o.wifi; wl: Networking.wifiEnabled
            opis: o.kabel ? o.tl("Połączono kablem") : o.siecWifi ? o.siecWifi.name : !o.wifi ? o.tl("Brak połączenia") : Networking.wifiEnabled ? o.tl("Wybierz sieć") : o.tl("Wi-Fi wyłączone")
            onKlik: if (o.wifi) Networking.wifiEnabled = !Networking.wifiEnabled }
          Binding { target: o.wifi; property: "scannerEnabled"; value: true; when: !!o.wifi && Networking.wifiEnabled }
          ListView { id: sieci; visible: count > 0; Layout.fillWidth: true; Layout.topMargin: -8; implicitHeight: Math.min(contentHeight, 236); clip: true; spacing: 2; ScrollBar.vertical: ScrollBar {}
            property string otwarta: ""; property string zle: ""
            model: ScriptModel { values: !Networking.wifiEnabled || !o.wifi ? [] : o.wifi.networks.values.filter(n => n.name).sort((a, b) => (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength)) }
            delegate: Rectangle { id: sw; required property var modelData; readonly property bool wolna: [WifiSecurityType.Open, WifiSecurityType.Owe].includes(modelData.security); readonly property bool rozw: sieci.otwarta === modelData.name
              width: sieci.width; height: rozw ? 96 : 42; radius: 10; color: rozw || sm.containsMouse ? "#24ffffff" : "transparent"
              Connections { target: sw.modelData; function onConnectionFailed(r) { sieci.zle = sw.modelData.name; if (!sw.wolna) sieci.otwarta = sw.modelData.name } function onConnectedChanged() { if (sw.modelData.connected && sw.rozw) sieci.otwarta = "" } }
              MouseArea { id: sm; width: parent.width; height: 42; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: { const n = sw.modelData; sieci.zle = ""; if (n.connected) n.disconnect(); else if (n.known || sw.wolna) n.connect(); else sieci.otwarta = sw.rozw ? "" : n.name } }
              Znak { x: 14; y: 11; n: "siec"; opacity: .35 + .65 * sw.modelData.signalStrength }
              Tekst { x: 46; y: 11; width: parent.width - 150; text: sw.modelData.name; font.weight: sw.modelData.connected ? 700 : 400; color: sw.modelData.connected ? o.slonce : o.jasny }
              Tekst { y: 12; anchors { right: parent.right; rightMargin: 14 } font.pixelSize: 13; color: sieci.zle === sw.modelData.name ? "#ff8a94" : o.cichy
                text: sw.modelData.stateChanging ? o.tl("Łączę") : sieci.zle === sw.modelData.name ? o.tl("Nie udało się") : sw.modelData.connected ? o.tl("Rozłącz") : sw.modelData.known ? o.tl("Zapisana") : sw.wolna ? o.tl("Bez hasła") : "" }
              RowLayout { visible: sw.rozw; anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 10 } spacing: 8
                TextField { id: hs; Layout.fillWidth: true; implicitHeight: 38; leftPadding: 12; echoMode: TextInput.Password; placeholderText: o.tl("Hasło"); color: o.jasny; placeholderTextColor: "#8e97cc"; font.pixelSize: 15; background: Rectangle { radius: 9; color: "#0b0f2b"; border.width: 2; border.color: hs.activeFocus ? o.slonce : "transparent" }
                  onVisibleChanged: if (visible) forceActiveFocus(); onAccepted: polacz(); Keys.onEscapePressed: sieci.otwarta = ""
                  function polacz() { if (text.length < 8) return; sieci.zle = ""; sw.modelData.connectWithPsk(text); text = "" } }
                Guzik { napis: o.tl("Połącz"); implicitHeight: 38; kolor: o.slonce; najazd: "#ffe48f"; znak: "#121639"; onKlik: hs.polacz() } } } }

          // bluetooth
          Wiersz { visible: !!o.bt; n: "bt"; tytul: "Bluetooth"; przelacznik: true; wl: o.bt?.enabled ?? false; onKlik: o.bt.enabled = !o.bt.enabled
            opis: { if (!o.bt?.enabled) return o.tl("Wyłączony"); const p = o.bt.devices.values.filter(d => d.connected).map(d => d.name); return p.length ? p.join(", ") : o.tl("Nic nie jest połączone") } }
          Column { visible: o.bt?.enabled ?? false; Layout.fillWidth: true; Layout.topMargin: -8; spacing: 2
            Repeater { model: ScriptModel { values: (o.bt?.devices.values ?? []).filter(d => d.paired).slice(0, 5) }
              Rectangle { id: ur; required property var modelData; width: parent.width; height: 42; radius: 10; color: um.containsMouse ? "#24ffffff" : "transparent"
                Tekst { x: 46; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 150; text: ur.modelData.name; font.weight: ur.modelData.connected ? 700 : 400; color: ur.modelData.connected ? o.slonce : o.jasny }
                Tekst { anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } font.pixelSize: 13; color: o.cichy; text: ur.modelData.connected ? (ur.modelData.batteryAvailable ? Math.round(ur.modelData.battery * 100) + "%" : o.tl("Rozłącz")) : o.tl("Połącz") }
                MouseArea { id: um; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ur.modelData.connected ? ur.modelData.disconnect() : ur.modelData.connect() } } }
            Guzik { napis: o.tl("Dodaj urządzenie"); znak: o.slonce; x: 34; onKlik: o.uruchom(["blueman-manager"]) } }

          RowLayout { Layout.fillWidth: true; Layout.topMargin: 2; spacing: 2
            Guzik { n: "suwaki"; napis: o.tl("Ustawienia"); onKlik: o.ustawienia() }
            Item { Layout.fillWidth: true }
            Guzik { n: "klodka"; onKlik: o.uruchom(["orbita-blokada"]) }
            Guzik { n: "restart"; onKlik: o.uruchom(["systemctl", "reboot"]) }
            Guzik { n: "moc"; najazd: o.koral; onKlik: o.uruchom(["systemctl", "poweroff"]) } } } } } }

  component Suwak: RowLayout { id: su; property string n; property real ile; signal zmiana(real v); signal znaczek(); Layout.fillWidth: true; spacing: 10
    Guzik { n: su.n || "x"; onKlik: su.znaczek() }
    Slider { id: sl; Layout.fillWidth: true; value: su.ile; onMoved: su.zmiana(value)
      background: Rectangle { anchors.verticalCenter: parent.verticalCenter; width: sl.width; height: 8; radius: 4; color: "#33ffffff"; Rectangle { width: sl.visualPosition * parent.width; height: 8; radius: 4; color: o.slonce } }
      handle: Rectangle { x: sl.visualPosition * (sl.width - 20); anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20; radius: 10; color: o.jasny } }
    Tekst { text: Math.round(su.ile * 100) + "%"; color: o.cichy; font.pixelSize: 13; Layout.preferredWidth: 38; horizontalAlignment: Text.AlignRight } }

  component Wiersz: Rectangle { id: wi; property string n; property string tytul; property string opis; property bool przelacznik: false; property bool wl: false; signal klik()
    Layout.fillWidth: true; implicitHeight: 62; radius: 12; color: wm.containsMouse ? "#2b3470" : o.noc2
    Znak { id: zn; n: wi.n || "x"; x: 16; anchors.verticalCenter: parent.verticalCenter; width: 24; height: 24 }
    Column { anchors { left: zn.right; leftMargin: 14; right: parent.right; rightMargin: wi.przelacznik ? 66 : 14; verticalCenter: parent.verticalCenter } Tekst { text: wi.tytul; font.weight: 700; font.pixelSize: 15 } Tekst { width: parent.width; text: wi.opis; color: o.cichy; font.pixelSize: 13 } }
    Rectangle { visible: wi.przelacznik; anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } width: 44; height: 24; radius: 12; color: wi.wl ? o.slonce : "#55ffffff"
      Rectangle { x: wi.wl ? 23 : 3; y: 3; width: 18; height: 18; radius: 9; color: wi.wl ? "#121639" : "#fff"; Behavior on x { NumberAnimation { duration: 130 } } } }
    MouseArea { id: wm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: wi.klik() } }

  // ---- powitanie i pomoc ----
  LazyLoader { active: o.pomoc
    PanelWindow { WlrLayershell.namespace: "orbita-pomoc"; WlrLayershell.layer: WlrLayer.Top; implicitWidth: 640; implicitHeight: 500; color: "transparent"
      Rectangle { anchors.fill: parent; radius: 20; color: "#fa121639"; border.width: 2; border.color: o.slonce
        ColumnLayout { anchors.fill: parent; anchors.margins: 32; spacing: 12
          Item { Layout.fillWidth: true; implicitHeight: 40
            Tekst { text: o.tl("Witaj w Orbicie"); font.pixelSize: 30; font.weight: 700; color: o.slonce; anchors.verticalCenter: parent.verticalCenter }
            Row { spacing: 6; anchors { right: parent.right; verticalCenter: parent.verticalCenter }
              Repeater { model: [["pl", "Polski"], ["en", "English"]]; Guzik { required property var modelData; napis: modelData[1]; znak: o.jezyk === modelData[0] ? "#121639" : o.jasny; kolor: o.jezyk === modelData[0] ? o.slonce : "#1fffffff"; najazd: o.jezyk === modelData[0] ? o.slonce : "#33ffffff"; onKlik: o.ustawJezyk(modelData[0]) } } } }
          Tekst { Layout.fillWidth: true; wrapMode: Text.Wrap; font.pixelSize: 16; text: o.tl("Wszystko zrobisz myszą. Skróty są dla chętnych.") }
          GridLayout { columns: 2; columnSpacing: 24; rowSpacing: 9; Layout.topMargin: 6
            Repeater { model: [o.tl("Klawisz Windows"), o.tl("Otwiera menu programów"), "Alt + Tab", o.tl("Przechodzi do następnego okna"), "Alt + F4", o.tl("Zamyka okno"), "Windows + ↑ / ↓", o.tl("Powiększa albo chowa okno"), o.tl("Windows + mysz"), o.tl("Przesuwa okno, chwytając gdziekolwiek"), "Windows + L", o.tl("Blokuje ekran"), "Windows + E / T", o.tl("Otwiera pliki / terminal"), "Windows + 1–4", o.tl("Zmienia pulpit"), "Print Screen", o.tl("Zapisuje zrzut w Obrazach")]
              Tekst { required property string modelData; required property int index; text: modelData; font.pixelSize: 15; font.weight: index % 2 ? 400 : 700; color: index % 2 ? o.cichy : o.jasny } } }
          Item { Layout.fillHeight: true }
          Guzik { Layout.alignment: Qt.AlignRight; napis: o.tl("Zaczynamy"); kolor: o.slonce; najazd: "#ffe48f"; znak: "#121639"; implicitHeight: 42; onKlik: { ust.powitanie = false; o.pomoc = false } } } } } }
}
