import QtQuick

import "../Theme"

// Thin read-only usage bar (same track and fill as BarSlider, no knob).
Item {
    id: meter

    property real value: 0            // 0..1
    property color color: Theme.accent

    implicitWidth: 120
    implicitHeight: 6

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.track
    }
    Rectangle {
        width: Math.max(height, parent.width * Math.max(0, Math.min(1, meter.value)))
        height: parent.height
        radius: height / 2
        color: meter.color
        visible: meter.value > 0
        Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    }
}
