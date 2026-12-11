pragma Singleton

import QtQuick
import Quickshell

// Colours, font and icons shared by every bar and popup, so they are set in
// one place. Colours are Gruvbox dark.
Singleton {
    readonly property color surface: "#282828"   // pill background
    readonly property color accent: "#d79921"    // icons, stats, active workspace
    readonly property color text: "#ebdbb2"      // window title, occupied workspaces
    readonly property color muted: "#928374"     // empty workspaces, labels
    readonly property color separator: "#AAAAAA"
    readonly property color track: "#3c3836"     // slider/meter track (bg1)
    readonly property color border: "#504945"    // popup outline (bg2)
    readonly property color warning: "#fe8019"   // orange: hot, nearly full, mic in use
    readonly property color danger: "#fb4934"    // red: very hot, full

    // Monospaced, so numbers that change (speeds, percentages) keep their width.
    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 12
    readonly property int smallFontSize: 10

    // Colour for a temperature in °C
    function tempColor(celsius) {
        return celsius >= 85 ? danger : celsius >= 70 ? warning : accent
    }
    // Colour for a "how full" percentage
    function usageColor(percent) {
        return percent >= 95 ? danger : percent >= 85 ? warning : accent
    }

    // Nerd Font glyphs, named as in the font
    readonly property var icons: ({
        upload: "",                       // fa-upload
        download: "",                     // fa-download
        memory: "",                       // fae-chip
        cpu: "",                          // oct-cpu
        gpu: "\u{F08AE}",                       // md-expansion_card
        disk: "\u{F02CA}",                      // md-harddisk
        hdmiAudio: "\u{F101E}",                 // md-cast_audio
        jackAudio: "\u{F186C}",                 // md-audio_input_stereo_minijack
        bluetoothAudio: "\u{F0970}",            // md-headphones_bluetooth
        muted: "\u{F0581}",                     // md-volume_off
        speaker: "\u{F04C3}",                   // md-speaker
        microphone: "\u{F036C}",                // md-microphone
        microphoneOff: "\u{F036D}",             // md-microphone_off
        screenShare: "\u{F1483}",               // md-monitor_share
        ethernet: "\u{F0201}",                  // md-ethernet_cable
        wifi: "\u{F05A9}",                      // md-wifi
        offline: "\u{F0202}",                   // md-ethernet_cable_off
        bell: "\u{F009A}",                      // md-bell
        bellBadge: "\u{F116B}",                 // md-bell_badge
        bellOff: "\u{F009B}",                   // md-bell_off
        music: "\u{F075A}",                     // md-music
        play: "\u{F040A}",                      // md-play
        pause: "\u{F03E4}",                     // md-pause
        next: "\u{F04AD}",                      // md-skip_next
        previous: "\u{F04AE}",                  // md-skip_previous
        check: "\u{F012C}",                     // md-check
        app: "\u{F08C6}",                       // md-application
        home: "\u{F02DC}",                      // md-home
        lock: "\u{F033E}",                      // md-lock
        account: "\u{F0004}",                   // md-account
    })
}
