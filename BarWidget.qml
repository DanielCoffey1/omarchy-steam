import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "danielcoffey1.steam"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight
  property bool popupOpen: false
  property var games: []
  property bool failed: false
  function close() { popupOpen = false }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
  Timer {
    interval: 3000
    repeat: true
    running: root.popupOpen && root.games.some(game => !game.ready)
    onTriggered: if (!scan.running) scan.running = true
  }
  Process {
    id: scan
    command: ["python3", Quickshell.env("HOME") + "/.config/omarchy/plugins/danielcoffey1.steam/games.py"]
    stdout: StdioCollector {
      onStreamFinished: {
        try { const next = JSON.parse(text); if (JSON.stringify(root.games) !== JSON.stringify(next)) root.games = next; root.failed = false }
        catch (e) { root.games = []; root.failed = true }
      }
    }
  }
  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰓓"
    tooltipText: strings.t("title")
    onPressed: {
      root.popupOpen = !root.popupOpen
      if (root.popupOpen) scan.running = true
    }
  }
  component LabelText: Text {
    textFormat: Text.PlainText
    color: Commons.Color.popups.text
    font.family: Style.font.family
    font.pixelSize: Style.font.body
  }
  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: fittedContentWidth(Style.space(380))
    contentHeight: fittedContentHeight(column.implicitHeight)
    Column {
      id: column
      width: parent.width
      spacing: Style.space(8)
      LabelText {
        text: strings.t("title")
        font.bold: true
        font.pixelSize: Style.font.subtitle
      }
      LabelText {
        visible: !root.games.length
        text: strings.t(scan.running ? "loading" : root.failed ? "error" : "empty")
      }
      ListView {
        width: parent.width
        height: Math.min(10, count) * Style.space(36)
        clip: true
        model: root.games
        delegate: Rectangle {
          required property var modelData
          width: ListView.view.width
          height: Style.space(36)
          radius: Style.space(5)
          color: mouse.containsMouse ? Qt.alpha(Commons.Color.popups.text, 0.12) : "transparent"
          opacity: modelData.ready ? 1 : 0.65
          Image {
            id: gameIcon
            anchors.left: parent.left
            anchors.leftMargin: Style.space(6)
            anchors.verticalCenter: parent.verticalCenter
            width: Style.space(24)
            height: width
            source: modelData.icon || ""
            asynchronous: true
            fillMode: Image.PreserveAspectFit
            mipmap: true
          }
          LabelText {
            anchors.centerIn: gameIcon
            visible: gameIcon.status !== Image.Ready
            text: "󰓓"
            font.pixelSize: Style.space(18)
          }
          LabelText {
            anchors.left: gameIcon.right
            anchors.right: status.left
            anchors.margins: Style.space(7)
            anchors.verticalCenter: parent.verticalCenter
            text: modelData.name
            elide: Text.ElideRight
          }
          LabelText {
            id: status
            anchors.right: parent.right
            anchors.rightMargin: Style.space(7)
            anchors.verticalCenter: parent.verticalCenter
            text: modelData.ready ? "󰐊" : " " + (modelData.estimated ? "~" : "") + Commons.I18n.formatNumber(modelData.percent) + "%"
          }
          MouseArea {
            id: mouse
            anchors.fill: parent
            enabled: modelData.ready
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
              root.close()
              Quickshell.execDetached(["steam", "-applaunch", modelData.appid])
            }
          }
        }
      }
    }
  }
}
