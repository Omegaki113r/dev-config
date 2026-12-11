import QtQuick

import Quickshell
import Quickshell.Services.Greetd
import Quickshell.Wayland

import "Components"

// Login screen. greetd runs it as the "greeter" user inside a small Hyprland
// (greeter/hyprland.lua); scripts/install_greeter.sh installs it to
// /etc/greetd/greeter. It uses the same sign-in view as the lock screen.
// After a correct password greetd starts Hyprland for you, then this exits.
ShellRoot {
    id: root

    // Pre-filled user name (it can still be changed on the screen)
    readonly property string defaultUser: "om3g4"
    // What runs after logging in, the same as typing it on a console
    readonly property var session: ["start-hyprland"]
    readonly property var sessionEnvironment: [
        "XDG_SESSION_TYPE=wayland",
        "XDG_SESSION_DESKTOP=Hyprland",
        "XDG_CURRENT_DESKTOP=Hyprland",
    ]

    readonly property var mainScreen: Quickshell.screens.find(s => s.name == "HDMI-A-1") ?? Quickshell.screens[0]

    property bool busy: false
    property string message: Greetd.available ? "" : "greetd is not running (preview only)"
    property bool messageIsError: !Greetd.available
    // Password typed before greetd asked for it; handed over at the prompt
    property string pendingPassword: ""
    // Last info/error text from greetd (e.g. "account locked"), shown on failure
    property string notice: ""

    signal failed()

    function submit(user: string, password: string): void {
        if (busy || !Greetd.available) return
        busy = true
        message = ""
        notice = ""
        pendingPassword = password
        if (Greetd.state !== GreetdState.Inactive) Greetd.cancelSession()
        Greetd.createSession(user)
    }

    function fail(text: string): void {
        busy = false
        pendingPassword = ""
        message = notice !== "" ? notice : text
        messageIsError = true
        failed()
    }

    Connections {
        target: Greetd

        function onAuthMessage(message: string, error: bool, responseRequired: bool, echoResponse: bool): void {
            if (!responseRequired) {
                if (message !== "") root.notice = message.trim()
                Greetd.respond("")
            } else if (!echoResponse && root.pendingPassword !== "") {
                Greetd.respond(root.pendingPassword)
                root.pendingPassword = ""
            } else {
                // A second password prompt or a visible question (e.g. a code)
                Greetd.cancelSession()
                root.fail("Unsupported login step: " + message.trim())
            }
        }
        // greetd ends the attempt itself; the next submit() starts a new one
        function onAuthFailure(message: string): void {
            root.fail("Wrong password")
        }
        function onError(error: string): void {
            root.fail("Login error: " + error)
        }
        function onReadyToLaunch(): void {
            root.message = "Starting Hyprland…"
            root.messageIsError = false
            Greetd.launch(root.session, root.sessionEnvironment)
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window
            required property var modelData
            screen: modelData

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "greeter"
            WlrLayershell.keyboardFocus: window.screen === root.mainScreen
                ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            AuthScreen {
                id: authScreen
                anchors.fill: parent
                wallpaper: Qt.resolvedUrl("wallpaper.jpg")
                logoSource: Qt.resolvedUrl("assets/title_logo.png")
                user: root.defaultUser
                userEditable: true
                showInput: window.screen === root.mainScreen
                busy: root.busy
                message: root.message
                messageIsError: root.messageIsError
                onSubmitted: (user, password) => root.submit(user, password)
            }

            Connections {
                target: root
                function onFailed(): void { authScreen.fail() }
            }
        }
    }
}
