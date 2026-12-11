import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Services.Pipewire

import "../Components"
import "../Theme"

// Drop-down under the audio pill:
//  - output devices (pick where sound goes; shown when there is more than one)
//  - volume of the current output, with mute
//  - microphone volume, with mute (shown when there is a microphone)
//  - per-application volume (shown while apps are playing)
BarPopup {
    id: root

    required property string icon            // current output icon from the bar

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var outputs: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    // Apps playing audio. (Filter on the node type: details like media.class
    // are only filled in once a node is tracked.)
    readonly property var appStreams: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioOutStream)
    property int drags: 0                     // sliders being dragged right now

    keepOpen: drags > 0
    cardWidth: 300

    // Bind the nodes shown here so their volume/mute can be read and changed
    PwObjectTracker { objects: root.outputs.concat(root.appStreams, root.source ? [root.source] : []) }

    component Header: BarText {
        color: Theme.muted
        font.pixelSize: Theme.smallFontSize
    }

    // One "icon  slider  42%" row; clicking the icon mutes
    component VolumeRow: RowLayout {
        id: row
        property var audio: null
        property string icon: ""
        spacing: 10

        BarText {
            text: row.icon
            font.pixelSize: Theme.fontSize + 4
            Layout.preferredWidth: 22
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: if (row.audio) row.audio.muted = !row.audio.muted
            }
        }
        BarSlider {
            Layout.fillWidth: true
            value: row.audio?.volume ?? 0
            dimmed: row.audio?.muted ?? false
            onPressedChanged: root.drags += pressed ? 1 : -1
            onMoved: v => {
                if (!row.audio) return
                row.audio.volume = v
                if (v > 0 && row.audio.muted) row.audio.muted = false
            }
        }
        BarText {
            text: String(Math.round((row.audio?.volume ?? 0) * 100)).padStart(3) + "%"
            color: Theme.text
        }
    }

    // ---- Output devices ----
    Header {
        Layout.fillWidth: true
        text: root.outputs.length > 1 ? "Output" : (root.sink?.description || "No audio output")
        elide: Text.ElideRight
    }
    Repeater {
        model: root.outputs.length > 1 ? root.outputs : []
        Item {
            id: outputRow
            required property var modelData
            readonly property bool current: modelData === root.sink
            Layout.fillWidth: true
            implicitHeight: outputLine.implicitHeight

            RowLayout {
                id: outputLine
                anchors.fill: parent
                spacing: 8
                BarText {
                    text: outputRow.current ? Theme.icons.check : ""
                    Layout.preferredWidth: 14
                }
                BarText {
                    Layout.fillWidth: true
                    text: outputRow.modelData.description || outputRow.modelData.nickname || outputRow.modelData.name
                    color: outputRow.current ? Theme.text : Theme.muted
                    elide: Text.ElideRight
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Pipewire.preferredDefaultAudioSink = outputRow.modelData
            }
        }
    }

    // ---- Volume of the current output ----
    VolumeRow {
        Layout.fillWidth: true
        audio: root.sink?.audio ?? null
        icon: root.icon
    }

    // ---- Microphone ----
    Header { text: "Microphone"; visible: root.source !== null }
    VolumeRow {
        Layout.fillWidth: true
        visible: root.source !== null
        audio: root.source?.audio ?? null
        icon: root.source?.audio?.muted ? Theme.icons.microphoneOff : Theme.icons.microphone
    }

    // ---- Applications ----
    Header { text: "Applications"; visible: root.appStreams.length > 0 }
    Repeater {
        model: root.appStreams
        ColumnLayout {
            id: appRow
            required property var modelData
            Layout.fillWidth: true
            spacing: 2

            BarText {
                Layout.fillWidth: true
                text: appRow.modelData.properties["application.name"] || appRow.modelData.description || appRow.modelData.name
                color: Theme.text
                font.pixelSize: Theme.smallFontSize
                elide: Text.ElideRight
            }
            VolumeRow {
                Layout.fillWidth: true
                audio: appRow.modelData.audio
                icon: appRow.modelData.audio?.muted ? Theme.icons.muted : Theme.icons.app
            }
        }
    }
}
