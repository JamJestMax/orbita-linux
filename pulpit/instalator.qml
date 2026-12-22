//@ pragma AppId orbita-instalator
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Io
import "jezyki.js" as Jezyki

ShellRoot { id: o
  readonly property color noc: "#121639"
  readonly property color noc2: "#1f2654"
  readonly property color jasny: "#f4efe0"
  readonly property color cichy: "#aeb5dd"
  readonly property color slonce: "#ffd75e"
  readonly property color koral: "#ea4452"
  property int krok: 0        // 0 dysk, 1 konto, 2 potwierdzenie, 3 instalacja, 4 koniec
  property var dyski: []
  property var dysk: null
  property int procent: 0
  property string etap: ""
  property string blad: ""
  FileView { id: ustaw; path: Quickshell.env("HOME") + "/.config/orbita.json"; blockLoading: true; printErrors: false; JsonAdapter { id: ust; property string jezyk: "" } }
  readonly property string jezyk: ust.jezyk || ((Quickshell.env("LANG") ?? "pl").startsWith("pl") ? "pl" : "en")
  function tl(s) { return jezyk === "en" ? Jezyki.en[s] ?? s : s }
  function gb(n) { return Math.round(n / 1e9) + " GB" }
  Process { id: lista; running: true; command: ["sudo", "orbita-instaluj", "--dyski"]; stdout: StdioCollector { onStreamFinished: { try { o.dyski = JSON.parse(text) } catch (e) { o.dyski = [] } } } }
  Process { id: praca; stdinEnabled: true
    onStarted: { write(haslo.text + "\n"); haslo.text = haslo2.text = "" }
    stdout: SplitParser { onRead: l => { const m = l.match(/^POSTEP (\d+) (.*)/); if (m) { o.procent = +m[1]; o.etap = o.tl(m[2]) } else if (l.startsWith("BLAD ")) o.blad = o.tl(l.slice(5)); else if (l === "GOTOWE") o.krok = 4 } }
    onExited: k => { if (k !== 0 && !o.blad) o.blad = o.tl("Instalacja przerwana (kod ") + k + ")." } }

  component Tekst: Text { color: o.jasny; font.family: "Inter, Noto Sans"; font.pixelSize: 16; wrapMode: Text.Wrap; Layout.fillWidth: true }
  component Guzik: Rectangle { id: g; property string napis; property color kolor: o.slonce; property color tusz: "#121639"; property bool czynny: true; signal klik()
    implicitWidth: t.implicitWidth + 44; implicitHeight: 46; radius: 12; color: kolor; opacity: czynny ? 1 : .35; scale: m.pressed ? .96 : m.containsMouse && czynny ? 1.03 : 1; Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutBack } }
    Text { id: t; anchors.centerIn: parent; text: g.napis; color: g.tusz; font { family: "Inter, Noto Sans"; pixelSize: 16; weight: 700 } }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; enabled: g.czynny; cursorShape: Qt.PointingHandCursor; onClicked: g.klik() } }
  component Pole: TextField { Layout.fillWidth: true; implicitHeight: 48; leftPadding: 16; color: o.jasny; placeholderTextColor: "#8e97cc"; font.pixelSize: 16; background: Rectangle { radius: 12; color: o.noc2; border.width: 2; border.color: parent.activeFocus ? o.slonce : "transparent" } }

  component Ptaszek: CheckBox { id: pt; font.pixelSize: 15
    indicator: Rectangle { x: 2; anchors.verticalCenter: parent.verticalCenter; width: 24; height: 24; radius: 7; color: pt.checked ? o.slonce : o.noc2; border.width: 2; border.color: pt.checked || pt.hovered ? o.slonce : "#8e97cc"
      Text { anchors.centerIn: parent; visible: pt.checked; text: "✓"; color: o.noc; font { pixelSize: 17; weight: 800 } } }
    contentItem: Text { leftPadding: 38; text: pt.text; color: o.jasny; font: pt.font; verticalAlignment: Text.AlignVCenter } }

  FloatingWindow { title: o.tl("Instalacja Orbity"); implicitWidth: 860; implicitHeight: 600; color: o.noc; onVisibleChanged: if (!visible && o.krok !== 3) Qt.quit()
    // droga na orbite: rakieta leci razem z postepem
    Item { id: lewa; width: 250; height: parent.height
      Rectangle { anchors.fill: parent; color: "#0b0f2b" }
      Repeater { model: 46; Rectangle { required property int index; x: (index * 97) % 243; y: (index * 173) % 590; width: 1 + index % 3; height: width; radius: 2; color: "white"
          SequentialAnimation on opacity { loops: Animation.Infinite; NumberAnimation { from: .2; to: .95; duration: 900 + index * 61 } NumberAnimation { to: .2; duration: 1100 + index * 43 } } } }
      Rectangle { width: 330; height: 330; radius: 165; x: -40; y: parent.height - 120; gradient: Gradient { GradientStop { position: 0; color: "#3fbfae" } GradientStop { position: .5; color: "#0d3550" } } }
      Image { id: rak; width: 74; height: 74; x: 90; y: 400 - 330 * Math.max(o.krok === 4 ? 1 : o.procent / 100, o.krok < 3 ? o.krok * .03 : 0); Behavior on y { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }
        source: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><path d="M32 4c10 9 13 22 10 38H22C19 26 22 13 32 4z" fill="#f4efe0"/><path d="M32 4c5 4.500 8 10 9.500 15h-19C24 14 27 8.500 32 4z" fill="#ea4452"/><circle cx="32" cy="27" r="5.500" fill="#3fbfae" stroke="#121639" stroke-width="2.500"/><path d="M22 33l-9 13 9-2zM42 33l9 13-9-2z" fill="#ea4452"/></svg>')
        Rectangle { anchors { top: parent.bottom; topMargin: -22; horizontalCenter: parent.horizontalCenter } width: 14; radius: 7; visible: o.krok === 3 && !o.blad; gradient: Gradient { GradientStop { position: 0; color: "#ffd75e" } GradientStop { position: 1; color: "#00ff7a3c" } }
          SequentialAnimation on height { running: o.krok === 3; loops: Animation.Infinite; NumberAnimation { to: 44; duration: 130 } NumberAnimation { to: 28; duration: 110 } } } } }

    Item { anchors { left: lewa.right; right: parent.right; top: parent.top; bottom: parent.bottom; margins: 36 }
      ColumnLayout { visible: o.krok === 0; anchors.fill: parent; spacing: 14
        Tekst { text: o.tl("Gdzie zainstalować Orbitę?"); font.pixelSize: 28; font.weight: 700; color: o.slonce }
        Tekst { text: o.tl("Orbita zajmie cały wybrany dysk. Wszystko, co na nim jest, zostanie skasowane."); color: o.cichy }
        ListView { Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 10; model: o.dyski
          delegate: Rectangle { id: dl; required property var modelData; width: ListView.view.width; height: 84; radius: 14; opacity: modelData.zamaly ? .4 : 1; color: o.dysk === modelData ? "#33ffd75e" : dm.containsMouse ? "#2b3470" : o.noc2; border.width: 2; border.color: o.dysk === modelData ? o.slonce : "transparent"
            Column { anchors { left: parent.left; leftMargin: 20; right: roz.left; verticalCenter: parent.verticalCenter } spacing: 4
              Text { width: parent.width; elide: Text.ElideRight; text: o.tl(dl.modelData.model) + (dl.modelData.usb ? "  (USB)" : ""); color: o.jasny; font { pixelSize: 17; weight: 700 } }
              Text { width: parent.width; elide: Text.ElideRight; color: o.cichy; font.pixelSize: 14; text: dl.modelData.zamaly ? o.tl("Za mały, potrzeba co najmniej 20 GB") : dl.modelData.partycje || dl.modelData.zawartosc.length ? o.tl("Są na nim dane: ") + (dl.modelData.zawartosc.join(", ") || dl.modelData.partycje + o.tl(" partycji")) : o.tl("Pusty dysk") } }
            Text { id: roz; anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter } text: o.gb(dl.modelData.rozmiar); color: o.slonce; font { pixelSize: 22; weight: 700 } }
            MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; enabled: !dl.modelData.zamaly; onClicked: o.dysk = dl.modelData } }
          Tekst { visible: !o.dyski.length && !lista.running; width: parent.width; text: o.tl("Nie widzę żadnego wolnego dysku. Podłącz go i kliknij Odśwież.") } }
        RowLayout { Guzik { napis: o.tl("Odśwież"); kolor: o.noc2; tusz: o.jasny; onKlik: { o.dysk = null; lista.running = true } } Item { Layout.fillWidth: true } Guzik { napis: o.tl("Dalej"); czynny: !!o.dysk; onKlik: { o.krok = 1; uzyt.forceActiveFocus() } } } }

      ColumnLayout { visible: o.krok === 1; anchors.fill: parent; spacing: 12
        readonly property string zle: !/^[a-z][a-z0-9_-]{0,30}$/.test(uzyt.text) ? o.tl("Nazwa użytkownika: małe litery bez polskich znaków i spacji.") : !/^[a-zA-Z0-9][a-zA-Z0-9-]{0,62}$/.test(komp.text) ? o.tl("Nazwa komputera: litery, cyfry i myślnik.") : haslo.text.length < 4 ? o.tl("Hasło musi mieć co najmniej 4 znaki.") : haslo.text !== haslo2.text ? o.tl("Hasła nie są takie same.") : szyfr.checked && haslo.text.length < 8 ? o.tl("Do szyfrowania hasło musi mieć co najmniej 8 znaków.") : szyfr.checked && !/^[ -~]+$/.test(haslo.text) ? o.tl("Do szyfrowania hasło bez polskich znaków.") : szyfr.checked ? o.tl("Zapamiętaj to hasło. Bez niego nikt nie odzyska danych.") : ""
        id: konto
        readonly property bool dobrze: !zle || zle === o.tl("Zapamiętaj to hasło. Bez niego nikt nie odzyska danych.")
        Tekst { text: o.tl("Twoje konto"); font.pixelSize: 28; font.weight: 700; color: o.slonce }
        Pole { id: uzyt; placeholderText: o.tl("Nazwa użytkownika"); KeyNavigation.tab: komp }
        Pole { id: komp; placeholderText: o.tl("Nazwa komputera"); text: "orbita"; KeyNavigation.tab: haslo }
        Pole { id: haslo; placeholderText: o.tl("Hasło"); echoMode: TextInput.Password; KeyNavigation.tab: haslo2 }
        Pole { id: haslo2; placeholderText: o.tl("Powtórz hasło"); echoMode: TextInput.Password }
        Ptaszek { id: szyfr; text: o.tl("Zaszyfruj dysk tym hasłem (podasz je przy każdym włączeniu)") }
        Ptaszek { id: auto_; text: o.tl("Loguj bez pytania o hasło") }
        Tekst { text: konto.zle; color: o.cichy; font.pixelSize: 14 }
        Item { Layout.fillHeight: true }
        RowLayout { Guzik { napis: o.tl("Wstecz"); kolor: o.noc2; tusz: o.jasny; onKlik: o.krok = 0 } Item { Layout.fillWidth: true } Guzik { napis: o.tl("Dalej"); czynny: konto.dobrze; onKlik: { o.krok = 2; potw.forceActiveFocus() } } } }

      ColumnLayout { visible: o.krok === 2; anchors.fill: parent; spacing: 16
        Tekst { text: o.tl("Ostatnie sprawdzenie"); font.pixelSize: 28; font.weight: 700; color: o.slonce }
        Tekst { font.pixelSize: 18; text: o.tl("Skasuję w całości: ") + o.tl(o.dysk?.model ?? "") + ", " + o.gb(o.dysk?.rozmiar ?? 0) + " (" + (o.dysk?.sciezka ?? "") + ")." }
        Tekst { visible: !!o.dysk?.zawartosc.length; color: "#ff8d97"; text: o.tl("Przepadnie to, co na nim jest: ") + (o.dysk?.zawartosc.join(", ") ?? "") + o.tl(". Tego nie da się cofnąć.") }
        Tekst { color: o.cichy; text: o.tl("Innych dysków nie ruszam. Potrwa to kilka minut.") }
        Tekst { text: o.tl("Żeby potwierdzić, wpisz słowo KASUJ:") }
        Pole { id: potw; placeholderText: o.tl("KASUJ") }
        Item { Layout.fillHeight: true }
        RowLayout { Guzik { napis: o.tl("Wstecz"); kolor: o.noc2; tusz: o.jasny; onKlik: { potw.text = ""; o.krok = 1 } } Item { Layout.fillWidth: true }
          Guzik { napis: o.tl("Zainstaluj"); kolor: o.koral; tusz: "white"; czynny: potw.text.trim().toUpperCase() === o.tl("KASUJ"); onKlik: { o.krok = 3; praca.command = ["sudo", "orbita-instaluj", o.dysk.sciezka, uzyt.text, komp.text, auto_.checked ? "1" : "0", szyfr.checked ? "1" : "0", o.jezyk]; praca.running = true } } } }

      ColumnLayout { visible: o.krok === 3; anchors.fill: parent; spacing: 16
        Item { Layout.fillHeight: true }
        Tekst { text: o.blad ? o.tl("Nie udało się") : o.procent + "%"; font.pixelSize: 54; font.weight: 700; color: o.blad ? "#ff8d97" : o.slonce }
        Tekst { text: o.blad || o.etap; font.pixelSize: 19 }
        Rectangle { visible: !o.blad; Layout.fillWidth: true; height: 14; radius: 7; color: "#33ffffff"; Rectangle { height: 14; radius: 7; color: o.slonce; width: parent.width * o.procent / 100; Behavior on width { NumberAnimation { duration: 500 } } } }
        Tekst { visible: !o.blad; text: o.tl("Nie wyłączaj komputera i nie wyjmuj pendrive'a."); color: o.cichy }
        Item { Layout.fillHeight: true }
        Guzik { visible: !!o.blad; napis: o.tl("Zacznij od nowa"); onKlik: { o.blad = ""; o.procent = 0; potw.text = ""; o.dysk = null; lista.running = true; o.krok = 0 } } }

      ColumnLayout { visible: o.krok === 4; anchors.fill: parent; spacing: 16
        Item { Layout.fillHeight: true }
        Tekst { text: o.tl("Orbita zainstalowana"); font.pixelSize: 32; font.weight: 700; color: o.slonce }
        Tekst { text: o.tl("Uruchom komputer ponownie i wyjmij pendrive'a, gdy ekran zgaśnie."); font.pixelSize: 18 }
        Item { Layout.fillHeight: true }
        RowLayout { Guzik { napis: o.tl("Zostań tutaj"); kolor: o.noc2; tusz: o.jasny; onKlik: Qt.quit() } Item { Layout.fillWidth: true } Guzik { napis: o.tl("Uruchom ponownie"); onKlik: Quickshell.execDetached(["systemctl", "reboot"]) } } } } }
}
