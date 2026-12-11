import QtQuick

Rectangle {
    required property int in_width
    required property int in_height

    property int in_border_radius

    // Implicit (not explicit) size, so a parent Layout sizes it properly and
    // anchors.centerIn still works when it is placed outside a layout.
    implicitWidth: in_width
    implicitHeight: in_height

    radius: in_border_radius

    color: "#282828"
}
