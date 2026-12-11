import QtQuick

import "../Theme"

// Small bar graph of recent values, newest on the right. `values` is a list
// of numbers; bars are scaled to `maximum` (or to the largest value if 0).
Item {
    id: spark

    property var values: []
    property real maximum: 0
    property int slots: 60
    property color color: Theme.accent

    readonly property real scaleMax: maximum > 0 ? maximum : Math.max(0.0001, ...values)
    readonly property real slotWidth: width / slots

    implicitWidth: 240
    implicitHeight: 28

    Rectangle {
        anchors.fill: parent
        radius: 4
        color: Theme.track
        opacity: 0.6
    }

    Repeater {
        model: spark.values
        Rectangle {
            required property int index
            required property real modelData
            // Right-aligned: the last value sits at the right edge
            x: (spark.slots - spark.values.length + index) * spark.slotWidth
            width: Math.max(1, spark.slotWidth - 1)
            height: Math.max(1, spark.height * Math.min(1, modelData / spark.scaleMax))
            y: spark.height - height
            radius: 1
            color: spark.color
        }
    }
}
