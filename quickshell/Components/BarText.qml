import QtQuick

import "../Theme"

// Text in the bar's font, size and accent colour (override color as needed).
Text {
    color: Theme.accent
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    verticalAlignment: Text.AlignVCenter
}
