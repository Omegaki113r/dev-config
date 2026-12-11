import QtQuick
import QtQuick.Layouts

import "../Theme"

// Rounded background that lays out whatever is put inside it in a row and
// sizes itself to that content. Set implicitWidth/implicitHeight to override.
// Set interactive: true to get a pointer cursor and the clicked/wheel signals.
Rectangle {
    id: pill

    default property alias content: row.data
    property alias spacing: row.spacing
    property int padding: 10
    property bool interactive: false

    readonly property alias hovered: hover.hovered

    signal clicked(var mouse)
    signal wheel(var wheel)

    implicitHeight: 30
    implicitWidth: Math.max(implicitHeight, Math.ceil(row.implicitWidth) + 2 * padding)
    radius: height / 2
    color: Theme.surface

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6
    }

    HoverHandler { id: hover }

    MouseArea {
        anchors.fill: parent
        enabled: pill.interactive
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => pill.clicked(mouse)
        onWheel: wheel => pill.wheel(wheel)
    }
}
