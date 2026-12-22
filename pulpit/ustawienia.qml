//@ pragma AppId orbita-ustawienia
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Io
import "jezyki.js" as Jezyki

// Okno tylko pokazuje ustawienia. Zapisuje je pulpit (ipc "ustaw"), zeby dwa programy nie pisaly do jednego pliku.
ShellRoot { id: o
  readonly property color noc: "#121639"
  readonly property color noc2: "#1f2654"
  readonly property color jasny: "#f4efe0"
  readonly property color cichy: "#aeb5dd"
  readonly property color slonce: "#ffd75e"
  property int karta: 0
  FileView { path: Quickshell.env("HOME") + "/.config/orbita.json"; blockLoading: true; printErrors: false; watchChanges: true; onFileChanged: reload()
    JsonAdapter { id: ust; property string tapeta: "orbita"; property string jezyk: ""; property bool obok: false; property bool animacje: true } }
  readonly property string jezyk: ust.jezyk || ((Quickshell.env("LANG") ?? "pl").startsWith("pl") ? "pl" : "en")
  function tl(s) { return jezyk === "en" ? Jezyki.en[s] ?? s : s }
  function ustaw(k, w) { Quickshell.execDetached(["qs", "-p", Quickshell.env("ORBITA_PULPIT") || "/usr/share/orbita", "ipc", "call", "orbita", "ustaw", k, "" + w]) }
  Process { id: info; running: true; property var d: []
    command: ["sh", "-c", ". /etc/os-release; echo \"$PRETTY_NAME\"; uname -r; sed -n 's/^model name[^:]*: //p' /proc/cpuinfo | head -1; lspci 2>/dev/null | sed -nE 's/^[^ ]+ (VGA compatible|3D|Display) controller: //p' | paste -sd'\\t'; awk '/MemTotal/{printf \"%.0f GB\\n\", $2/1000000}' /proc/meminfo"]
    stdout: StdioCollector { onStreamFinished: info.d = text.split("\n") } }

  component Tekst: Text { color: o.jasny; font.family: "Inter, Noto Sans"; font.pixelSize: 15; wrapMode: Text.Wrap }
  component Naglowek: Tekst { font.pixelSize: 26; font.weight: 700; color: o.slonce }
  component Wybor: Rectangle { id: w; property string tytul; property string opis; property bool wl; property bool kolko: false; signal klik()
    Layout.fillWidth: true; implicitHeight: kw.implicitHeight + 28; radius: 12; color: wm.containsMouse ? "#2b3470" : o.noc2
    Column { id: kw; anchors { left: parent.left; leftMargin: 18; right: zn.left; rightMargin: 14; verticalCenter: parent.verticalCenter } spacing: 2
      Tekst { width: parent.width; text: w.tytul; font.weight: 700 } Tekst { width: parent.width; visible: text; text: w.opis; color: o.cichy; font.pixelSize: 14 } }
    Rectangle { id: zn; anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter } width: w.kolko ? 24 : 44; height: 24; radius: 12; color: w.wl ? o.slonce : w.kolko ? "transparent" : "#55ffffff"; border { width: w.kolko && !w.wl ? 2 : 0; color: "#8e97cc" }
      Rectangle { visible: !w.kolko || w.wl; anchors.verticalCenter: parent.verticalCenter; x: w.kolko ? 7 : w.wl ? 23 : 3; width: w.kolko ? 10 : 18; height: width; radius: width / 2; color: w.wl ? o.noc : "#fff"; Behavior on x { NumberAnimation { duration: 130 } } } }
    MouseArea { id: wm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: w.klik() } }

  FloatingWindow { title: o.tl("Ustawienia Orbity"); implicitWidth: 820; implicitHeight: 540; color: o.noc; onVisibleChanged: if (!visible) Qt.quit()
    Rectangle { id: bok; width: 200; height: parent.height; color: "#0b0f2b"
      Column { anchors { fill: parent; margins: 14; topMargin: 22 } spacing: 4
        Repeater { model: [o.tl("Tapeta"), o.tl("Okna i ruch"), o.tl("Język"), o.tl("O komputerze")]
          Rectangle { id: kr; required property string modelData; required property int index; width: parent.width; height: 42; radius: 10; color: o.karta === index ? "#33ffffff" : km.containsMouse ? "#1affffff" : "transparent"
            Tekst { anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } text: kr.modelData; font.weight: 600; color: o.karta === kr.index ? o.slonce : o.jasny }
            MouseArea { id: km; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: o.karta = kr.index } } } } }
    Item { anchors { left: bok.right; right: parent.right; top: parent.top; bottom: parent.bottom; margins: 30 }
      ColumnLayout { visible: o.karta === 0; anchors { left: parent.left; right: parent.right } spacing: 16
        Naglowek { text: o.tl("Tapeta") }
        GridLayout { Layout.fillWidth: true; columns: width > 900 ? 3 : 2; columnSpacing: 14; rowSpacing: 14
          Repeater { model: ["orbita", "zachod", "szmaragd"]
            Rectangle { id: tp; required property string modelData; Layout.fillWidth: true; implicitHeight: width * 9 / 16; radius: 8; color: ust.tapeta === modelData ? o.slonce : tm.containsMouse ? "#66ffffff" : "#22ffffff"
              Image { anchors { fill: parent; margins: 4 } source: Qt.resolvedUrl("tapety/" + tp.modelData + ".png"); sourceSize.width: 560; fillMode: Image.PreserveAspectCrop; asynchronous: true }
              MouseArea { id: tm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: o.ustaw("tapeta", tp.modelData) } } } } }
      ColumnLayout { visible: o.karta === 1; anchors { left: parent.left; right: parent.right } spacing: 12
        Naglowek { text: o.tl("Okna i ruch"); Layout.bottomMargin: 4 }
        Wybor { tytul: o.tl("Okna obok siebie"); opis: ust.obok ? o.tl("Okna same dzielą ekran") : o.tl("Okna pływają swobodnie"); wl: ust.obok; onKlik: o.ustaw("obok", !ust.obok) }
        Wybor { tytul: o.tl("Animacje"); opis: ust.animacje ? o.tl("Gwiazdy migają, okna sprężynują") : o.tl("Wyłączone"); wl: ust.animacje; onKlik: o.ustaw("animacje", !ust.animacje) } }
      ColumnLayout { visible: o.karta === 2; anchors { left: parent.left; right: parent.right } spacing: 12
        Naglowek { text: "Język / Language"; Layout.bottomMargin: 4 }
        Wybor { kolko: true; tytul: "Polski"; wl: o.jezyk === "pl"; onKlik: o.ustaw("jezyk", "pl") }
        Wybor { kolko: true; tytul: "English"; wl: o.jezyk === "en"; onKlik: o.ustaw("jezyk", "en") }
        Tekst { Layout.fillWidth: true; color: o.cichy; font.pixelSize: 14; text: o.tl("Pasek i menu zmienią się od razu, otwarte programy po ponownym uruchomieniu.") } }
      ColumnLayout { visible: o.karta === 3; anchors { left: parent.left; right: parent.right } spacing: 16
        Naglowek { text: o.tl("O komputerze") }
        GridLayout { Layout.fillWidth: true; columns: 2; columnSpacing: 26; rowSpacing: 12
          Repeater { model: ["System", info.d[0], o.tl("Jądro"), info.d[1], o.tl("Procesor"), info.d[2], o.tl("Grafika"), (info.d[3] ?? "").replace(/\t/g, "\n"), o.tl("Pamięć"), info.d[4]]
            Tekst { required property var modelData; required property int index; text: modelData || "?"; Layout.fillWidth: index % 2; Layout.alignment: Qt.AlignTop; font.weight: index % 2 ? 400 : 700; color: index % 2 ? o.jasny : o.cichy } } } } } }
}
