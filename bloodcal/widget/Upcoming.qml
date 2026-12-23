import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "bloodcal.upcoming"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight
  property string page: ""
  property bool tasks: false
  property bool earlier: false
  property var feed: null
  property bool failed: false
  property string syncStatus: ""
  property date today: new Date()
  readonly property color ink: Commons.Color.popups.text
  readonly property color accent: Commons.Color.accent
  readonly property var rows: grouped()
  Translations { id: tr; directory: Qt.resolvedUrl("i18n") }

  // Omarchy routes keyboard requests to the widget on the focused display.
  readonly property bool opened: page !== ""
  function open() { if (page !== "agenda") toggle("agenda") }
  function close() { page = "" }
  function toggle(next) {
    if (page === next) { close(); return }
    page = next
    if (next === "agenda") { tasks = false; earlier = false; refresh() }
  }
  function launch(arg) {
    close()
    Quickshell.execDetached(["bloodcal", arg])
  }
  function refresh() {
    today = new Date()
    if (!read.running) read.running = true
  }
  function grouped() {
    if (!feed) return []
    const items = tasks ? feed.tasks : feed.events
    const output = []
    let last = ""
    const tomorrow = new Date(today)
    tomorrow.setDate(today.getDate() + 1)
    for (const row of items) {
      if (row.finished && !earlier) continue
      const day = row.date <= Qt.formatDate(today, "yyyy-MM-dd") ? tr.t("today")
        : row.date === Qt.formatDate(tomorrow, "yyyy-MM-dd") ? tr.t("tomorrow")
        : Qt.formatDate(new Date(row.date + "T12:00:00"), "ddd, MMM d")
      if (day !== last) { output.push({heading:day}); last = day }
      output.push(row)
    }
    return output
  }
  Timer { running: root.page === "agenda"; interval: 60000; repeat: true; onTriggered: root.refresh() }
  Process {
    id: read
    command: ["timeout", "8s", "bloodcal", "widget", "upcoming"]
    stdout: StdioCollector { id: result; waitForEnd: true }
    onExited: function(code) {
      try {
        const data = JSON.parse(result.text)
        if (code !== 0 || !Array.isArray(data.events) || !Array.isArray(data.tasks)) throw Error()
        root.feed = data
        root.failed = false
      } catch (_) { root.failed = true; root.feed = null }
    }
  }
  Process {
    id: sync
    command: ["bloodcal", "sync"]
    onExited: function(code) {
      root.syncStatus = code === 0 ? "synced" : "failed"
      reset.restart()
      if (root.page === "agenda") root.refresh()
    }
  }
  Timer { id: reset; interval: 3000; onTriggered: root.syncStatus = "" }
  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰃭"
    tooltipText: "BloodCal"
    active: root.page !== ""
    onPressed: function(b) {
      if (b === Qt.MiddleButton) root.launch("--tray-open")
      else root.toggle(b === Qt.RightButton ? "menu" : "agenda")
    }
  }

  component Label: Text {
    textFormat: Text.PlainText
    font.family: Style.font.family
    font.pixelSize: Style.font.body
    color: root.ink
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
  }
  component Action: Rectangle {
    property alias caption: label.text
    property bool selected: false
    signal chosen()
    height: Style.space(32)
    implicitWidth: label.implicitWidth + Style.space(22)
    radius: Style.space(6)
    color: selected ? root.accent : area.containsMouse ? Qt.alpha(root.accent, 0.18) : Qt.alpha(root.ink, 0.05)
    Label {
      id: label
      anchors.centerIn: parent
      color: parent.selected ? Commons.Color.popups.background : root.ink
      font.bold: parent.selected
    }
    MouseArea {
      id: area
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: parent.chosen()
    }
  }
  KeyboardPanel {
    id: card
    owner: root
    anchorItem: root
    bar: root.bar
    open: root.page !== ""
    contentWidth: fittedContentWidth(Style.space(root.page === "menu" ? 218 : 398))
    contentHeight: fittedContentHeight(body.implicitHeight, Style.space(520))
    focusTarget: body
    Column {
      id: body
      width: parent.width
      spacing: Style.space(10)
      focus: true
      Keys.onEscapePressed: root.close()
      Column {
        visible: root.page === "menu"
        width: parent.width
        spacing: Style.space(5)
        Action { width: parent.width; caption: tr.t("quick"); onChosen: root.launch("--quick-add") }
        Action {
          width: parent.width
          caption: tr.t(sync.running ? "busy" : root.syncStatus || "sync")
          onChosen: if (!sync.running) sync.running = true
        }
        Action { width: parent.width; caption: tr.t("settings"); onChosen: root.launch("--settings") }
      }
      Row {
        visible: root.page === "agenda"
        width: parent.width
        spacing: Style.space(5)
        Action { caption: tr.t("events"); selected: !root.tasks; onChosen: root.tasks = false }
        Action { caption: tr.t("tasks"); selected: root.tasks; onChosen: root.tasks = true }
        Label {
          width: parent.width - x
          height: Style.space(32)
          horizontalAlignment: Text.AlignRight
          text: Qt.formatDate(root.today, "ddd, MMM d")
          font.bold: true
        }
      }
      ListView {
        id: list
        visible: root.page === "agenda"
        width: parent.width
        height: Math.max(Style.space(42), Math.min(contentHeight, Math.min(card.availableCardHeight || Style.space(520), Style.space(520)) - card.verticalContentInset - Style.space(84)))
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.rows
        Label {
          anchors.centerIn: parent
          visible: list.count === 0
          text: tr.t(root.failed ? "error" : !root.feed ? "load" : root.tasks ? "clear" : "empty")
        }
        delegate: Item {
          required property var modelData
          width: list.width
          height: Style.space(modelData.heading ? 31 : 54)
          Label {
            visible: !!modelData.heading
            height: parent.height
            text: modelData.heading || ""
            color: root.accent
            font.bold: true
          }
          Rectangle {
            anchors.fill: parent
            visible: !modelData.heading
            opacity: modelData.finished ? 0.55 : 1
            radius: Style.space(6)
            color: modelData.inProgress ? Qt.alpha(root.accent, 0.10) : "transparent"
            Label {
              id: timeLabel
              x: Style.space(5)
              width: Style.space(70)
              height: parent.height
              color: modelData.inProgress ? root.accent : root.ink
              text: modelData.inProgress ? tr.t("now") : modelData.allDay ? tr.t("all") : modelData.time || ""
            }
            Rectangle {
              x: timeLabel.x + timeLabel.width
              anchors.verticalCenter: parent.verticalCenter
              height: Style.space(30); width: Style.space(3); radius: width
              color: root.accent
              opacity: modelData.inProgress ? 1 : 0.5
            }
            Column {
              x: Style.space(89)
              anchors.verticalCenter: parent.verticalCenter
              width: parent.width - x - (join.visible ? join.width + Style.space(12) : 0)
              spacing: Style.space(3)
              Label { width: parent.width; text: modelData.title || ""; font.bold: true }
              Label { width: parent.width; text: modelData.calendar || "BloodCal"; opacity: 0.68; font.pixelSize: Style.font.bodySmall }
            }
            Action {
              id: join
              anchors.right: parent.right
              anchors.rightMargin: Style.space(4)
              anchors.verticalCenter: parent.verticalCenter
              visible: !!modelData.meeting
              selected: true
              caption: tr.t("join")
              onChosen: {
                if (!modelData.meeting.startsWith("https://")) return
                root.close()
                Quickshell.execDetached(["xdg-open", modelData.meeting])
              }
            }
          }
        }
      }
      Row {
        visible: root.page === "agenda"
        spacing: Style.space(6)
        Action { caption: tr.t("calendar"); onChosen: root.launch("--tray-open") }
        Action {
          visible: !root.tasks && !!root.feed && root.feed.events.some(e => e.finished)
          caption: tr.t("finished")
          selected: root.earlier
          onChosen: root.earlier = !root.earlier
        }
      }
    }
  }
}
