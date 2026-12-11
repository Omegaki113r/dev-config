import QtQuick

import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland

import "../Components"
import "../Theme"

// Lock screen: covers every screen until your password is typed.
//  - Locks only when asked: SUPER+L (hypr/hyprland.lua), `qs ipc call lock lock`
//    or `loginctl lock-session` (hypr/hypridle.conf; automatic locking is off)
//  - The password is checked through PAM like a console login ("login"), so
//    3 wrong passwords within 15 minutes lock the account for 10 minutes
//  - Uses the Wayland session-lock protocol: if quickshell dies while locked,
//    Hyprland keeps everything hidden. While locked, a marker file exists, and
//    a quickshell started while it is there locks again at once, so after a
//    crash restarting quickshell is enough (see "Lock screen" in the README)
Scope {
    id: root

    required property var mainScreen

    property bool locked: false
    property bool busy: false
    property string message: ""
    property bool messageIsError: false
    // Password typed before PAM asked for it; handed over at the prompt
    property string pendingPassword: ""
    // Last non-prompt PAM message (e.g. "account locked"), shown on failure
    property string pamNotice: ""

    readonly property string user: Quickshell.env("USER")
    readonly property string wallpaper: "file://" + Quickshell.env("HOME") + "/Pictures/Wallpapers/wallpaper-24.jpg"

    readonly property string marker: Quickshell.env("XDG_RUNTIME_DIR") + "/quickshell-locked"

    signal failed()

    onLockedChanged: {
        markerProcess.command = locked
            ? ["sh", "-c", "echo locked > \"$0\"", marker]
            : ["rm", "-f", marker]
        markerProcess.startDetached()
    }

    Process {
        id: markerProcess
    }

    // Read once at startup: the marker exists only if the last lock never ended.
    FileView {
        path: root.marker
        printErrors: false
        onLoaded: root.lock()
    }

    function lock(): void {
        if (locked) return
        message = ""
        messageIsError = false
        locked = true
    }

    function submit(password: string): void {
        if (busy) return
        busy = true
        message = ""
        pamNotice = ""
        if (pam.active && pam.responseRequired) {
            pam.respond(password)
        } else {
            pendingPassword = password
            if (!pam.active) pam.start()
        }
    }

    PamContext {
        id: pam
        // user: the logged-in user; config: "login"

        onResponseRequiredChanged: {
            if (responseRequired && root.pendingPassword !== "") {
                respond(root.pendingPassword)
                root.pendingPassword = ""
            }
        }
        onPamMessage: {
            if (!responseRequired && message !== "") root.pamNotice = message.trim()
        }
        onCompleted: result => {
            root.busy = false
            root.pendingPassword = ""
            if (result === PamResult.Success) {
                root.locked = false
                root.message = ""
            } else {
                root.message = root.pamNotice !== "" ? root.pamNotice
                    : result === PamResult.MaxTries ? "Too many attempts"
                    : "Wrong password"
                root.messageIsError = true
                root.failed()
            }
        }
        onError: error => {
            root.busy = false
            root.pendingPassword = ""
            root.message = "Could not check the password (" + PamError.toString(error) + ")"
            root.messageIsError = true
            root.failed()
        }
    }

    WlSessionLock {
        locked: root.locked

        WlSessionLockSurface {
            id: surface
            color: Theme.surface

            AuthScreen {
                id: authScreen
                anchors.fill: parent
                wallpaper: root.wallpaper
                logoSource: Qt.resolvedUrl("../StatusBar/assets/images/title_logo.png")
                user: root.user
                showInput: surface.screen === root.mainScreen
                busy: root.busy
                message: root.message
                messageIsError: root.messageIsError
                onSubmitted: (user, password) => root.submit(password)
            }

            Connections {
                target: root
                function onFailed(): void { authScreen.fail() }
            }
        }
    }

    IpcHandler {
        target: "lock"
        function lock(): void { root.lock() }
        function status(): bool { return root.locked }
    }
}
