import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

import Quickshell

import "../Theme"

// Full-screen sign-in view shared by the lock screen (quickshell/Lock) and the
// login screen (greeter/): blurred wallpaper, clock, logo, user and password.
// It only draws and collects input; whoever uses it checks the password and
// sets busy / message, and calls fail() after a wrong password.
Item {
    id: root

    property url wallpaper
    property url logoSource
    property string user
    property bool userEditable: false   // login screen: the user name can be changed
    property bool showInput: true       // with several screens, only one asks for the password
    property bool busy: false
    property string message: ""
    property bool messageIsError: false

    signal submitted(string user, string password)

    // Wrong password: shake the field and empty it.
    function fail(): void {
        password.text = ""
        shake.restart()
        password.forceActiveFocus()
    }

    function focusInput(): void {
        if (userEditable && userInput.text === "") userInput.forceActiveFocus()
        else password.forceActiveFocus()
    }

    function submit(): void {
        if (root.busy) return
        const name = root.userEditable ? userInput.text.trim() : root.user
        if (name === "") { userInput.forceActiveFocus(); return }
        if (password.text === "") return
        root.submitted(name, password.text)
    }

    Component.onCompleted: focusInput()
    onShowInputChanged: if (showInput) focusInput()

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // Background: wallpaper, blurred and darkened; plain colour until it loads
    Rectangle {
        anchors.fill: parent
        color: Theme.surface
    }
    Image {
        id: wallpaperImage
        anchors.fill: parent
        source: root.wallpaper
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }
    MultiEffect {
        anchors.fill: parent
        source: wallpaperImage
        visible: wallpaperImage.status === Image.Ready
        blurEnabled: true
        blur: 1.0
        blurMax: 64
        brightness: -0.3
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 6

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: 96
            font.bold: true
        }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
            color: Theme.accent
            font.family: Theme.fontFamily
            font.pixelSize: 20
        }

        Item { Layout.preferredHeight: 40 }

        // Logo, masked to a circle, with an accent ring
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            visible: root.showInput
            implicitWidth: 104
            implicitHeight: 104
            radius: width / 2
            color: Theme.accent

            Image {
                id: logo
                anchors.centerIn: parent
                width: 96
                height: 96
                source: root.logoSource
                sourceSize: Qt.size(192, 192)
                fillMode: Image.PreserveAspectCrop
                smooth: true
                visible: false
            }
            MultiEffect {
                anchors.fill: logo
                source: logo
                maskEnabled: true
                maskSource: logoMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
            Item {
                id: logoMask
                anchors.fill: logo
                layer.enabled: true
                visible: false
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                }
            }
        }

        // User name: plain text on the lock screen, a field on the login screen
        Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 8
            visible: root.showInput && !root.userEditable
            text: root.user
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: 18
        }
        Field {
            id: userField
            Layout.topMargin: 8
            visible: root.showInput && root.userEditable
            icon: Theme.icons.account
            active: userInput.activeFocus

            TextInput {
                id: userInput
                Layout.fillWidth: true
                text: root.user
                enabled: !root.busy
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 2
                selectByMouse: true
                clip: true
                Keys.onReturnPressed: password.forceActiveFocus()
                Keys.onEnterPressed: password.forceActiveFocus()
                Keys.onTabPressed: password.forceActiveFocus()
            }
        }

        Field {
            id: passwordField
            Layout.topMargin: root.userEditable ? 0 : 8
            visible: root.showInput
            icon: Theme.icons.lock
            active: password.activeFocus

            TextInput {
                id: password
                Layout.fillWidth: true
                enabled: !root.busy
                echoMode: TextInput.Password
                passwordCharacter: "•"
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 2
                clip: true
                Keys.onReturnPressed: root.submit()
                Keys.onEnterPressed: root.submit()
                Keys.onEscapePressed: text = ""
                Keys.onBacktabPressed: if (root.userEditable) userInput.forceActiveFocus()

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: password.text === ""
                    text: root.busy ? "Checking…" : "Password"
                    color: Theme.muted
                    font: password.font
                }
            }

            SequentialAnimation {
                id: shake
                NumberAnimation { target: passwordField; property: "Layout.leftMargin"; to: 24; duration: 50 }
                NumberAnimation { target: passwordField; property: "Layout.leftMargin"; to: -24; duration: 80 }
                NumberAnimation { target: passwordField; property: "Layout.leftMargin"; to: 12; duration: 70 }
                NumberAnimation { target: passwordField; property: "Layout.leftMargin"; to: 0; duration: 60 }
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 340
            Layout.preferredHeight: 40
            visible: root.showInput
            text: root.message
            color: root.messageIsError ? Theme.danger : Theme.muted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
    }

    // Rounded input box with an icon; accent border while it has focus.
    component Field: Rectangle {
        id: field
        default property alias content: fieldRow.data
        property string icon
        property bool active: false

        Layout.alignment: Qt.AlignHCenter
        implicitWidth: 320
        implicitHeight: 46
        radius: height / 2
        color: Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.85)
        border.width: 2
        border.color: active ? Theme.accent : Theme.border
        Behavior on border.color { ColorAnimation { duration: 150 } }

        RowLayout {
            id: fieldRow
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            spacing: 12

            Text {
                text: field.icon
                color: field.active ? Theme.accent : Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 16
            }
        }
    }
}
