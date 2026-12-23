import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "bloodcal.upcoming"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property var events: []
  function safe(value) {
    return String(value || "").slice(0, 100).replace(/[\x00-\x1f\x7f-\x9f\u202a-\u202e\u2066-\u2069]/g, " ")
      .replace(/&/g, "＆").replace(/</g, "‹").replace(/>/g, "›")
  }
  function refresh() {
    if (!feed.running) feed.running = true
  }
  function description(event) {
    return safe(event.date) + " " + (event.allDay ? "All day" : safe(event.time)) + " · " + safe(event.title)
  }

  Component.onCompleted: refresh()
  Timer {
    interval: 60000
    repeat: true
    running: true
    onTriggered: root.refresh()
  }
  Process {
    id: feed
    command: ["timeout", "5s", "bloodcal", "widget", "upcoming"]
    stdout: StdioCollector { id: result; waitForEnd: true }
    onExited: function(code) {
      if (code !== 0) { root.events = []; return }
      try {
        const data = JSON.parse(result.text)
        root.events = data.version === 1 && Array.isArray(data.events) ? data.events.slice(0, 12) : []
      } catch (_) { root.events = [] }
    }
  }
  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.events.length ? root.safe(root.events[0].title).slice(0, 28) : "BloodCal"
    tooltipText: root.events.length
      ? root.events.map(function(e) { return root.description(e) }).join("\n")
      : "No upcoming events"
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.MiddleButton) root.refresh()
      else if (root.bar) root.bar.run("bloodcal")
    }
  }
}
