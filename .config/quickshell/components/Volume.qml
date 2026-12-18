import Quickshell.Services.Pipewire
import Quickshell
import QtQuick
import qs.config
import qs.colors

Item {
    id: root

    width: Config.sizes.barIcon
    height: Config.sizes.barIcon
    anchors.horizontalCenter: parent.horizontalCenter

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool ready: sink?.ready ?? false
    readonly property real volume: ready ? (sink?.audio?.volume ?? 0) : 0
    readonly property int volumePercent: Math.round(volume * 100)
    property bool outputOpened: false
    property real anchorX: 0
    property bool anchorBottom: false

    function toggleOutputs() {
        if (outputOpened) { outputOpened = false; return; }
        if (reopenGuard.running) return;
        const w = root.QsWindow.window;
        const p = root.mapToItem(null, 0, 0);
        anchorX = (w ? w.width : p.x + root.width) - p.x + Config.spacing.sm - 1;
        anchorBottom = w && p.y + root.height / 2 > w.height / 2;
        outputOpened = true;
    }
    onOutputOpenedChanged: if (!outputOpened) reopenGuard.restart()
    Timer { id: reopenGuard; interval: 300 }

    readonly property string icon: {
        if (!ready || muted)
            return String.fromCodePoint(0xF075F);
        if (volumePercent < 34)
            return String.fromCodePoint(0xF057F);
        if (volumePercent < 67)
            return String.fromCodePoint(0xF0580);
        return String.fromCodePoint(0xF057E);
    }

    Text {
        id: iconText
        text: root.icon
        anchors.centerIn: parent
        font.pixelSize: Config.sizes.barIcon
        color: Colors.foreground
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor

        onClicked: event => {
            if (event.button === Qt.RightButton)
                root.toggleOutputs();
            else if (root.sink?.audio)
                root.sink.audio.muted = !root.sink.audio.muted;
        }

        onWheel: wheel => {
            if (!root.sink?.audio)
                return;
            const step = 0.05;
            const delta = wheel.angleDelta.y > 0 ? step : -step;
            root.sink.audio.volume = Math.max(0, Math.min(1, root.volume + delta));
        }
    }

    PopupWindow {
        id: popup
        anchor.item: root
        anchor.rect.x: root.anchorX
        anchor.rect.width: 1
        anchor.rect.height: root.height
        anchor.edges: Edges.Right | (root.anchorBottom ? Edges.Bottom : Edges.Top)
        anchor.gravity: Edges.Right | (root.anchorBottom ? Edges.Top : Edges.Bottom)
        anchor.adjustment: PopupAdjustment.Slide
        implicitWidth: 380
        implicitHeight: card.implicitHeight
        color: "transparent"
        visible: root.outputOpened
        grabFocus: true
        onVisibleChanged: if (!visible && root.outputOpened) root.outputOpened = false

        FocusScope {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: root.outputOpened = false
            Rectangle {
                id: card
                width: parent.width
                implicitHeight: content.implicitHeight + Config.spacing.xl * 2
                radius: Config.rounding.sm
                color: Qt.alpha(Colors.background, Config.appearance.popupOpacity)
                border.color: Colors.outlineVariant
                Column {
                    id: content
                    x: Config.spacing.xl; y: Config.spacing.xl
                    width: parent.width - Config.spacing.xl * 2
                    spacing: Config.spacing.lg
                    Text { text: "Audio output"; color: Colors.foreground; font.family: Config.font.family; font.pixelSize: Config.font.md; font.bold: true }
                    Rectangle { width: parent.width; height: 1; color: Colors.outlineVariant }
                    Flickable {
                        width: parent.width
                        height: Math.min(outputs.implicitHeight, 300)
                        contentHeight: outputs.implicitHeight
                        clip: true
                        Column {
                            id: outputs
                            width: parent.width
                            Repeater {
                                model: Pipewire.nodes
                                delegate: Item {
                                    id: row
                                    required property var modelData
                                    readonly property bool eligible: modelData.isSink && !modelData.isStream && !!modelData.audio
                                    readonly property bool selected: modelData === Pipewire.defaultAudioSink
                                    width: outputs.width; height: eligible ? 46 : 0
                                    visible: eligible
                                    Rectangle { anchors.fill: parent; radius: Config.rounding.sm; color: outputArea.containsMouse ? Qt.alpha(Colors.surfaceHighest, 0.6) : "transparent" }
                                    Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: row.selected ? "✓" : "○"; color: row.selected ? Colors.primary : Colors.mutedForeground; font.pixelSize: Config.font.md }
                                    Column {
                                        x: 44; width: parent.width - 56; anchors.verticalCenter: parent.verticalCenter
                                        Text { width: parent.width; elide: Text.ElideRight; text: row.modelData.description || row.modelData.nickname || row.modelData.name; color: row.selected ? Colors.primary : Colors.foreground; font.family: Config.font.family; font.pixelSize: Config.font.base; font.bold: row.selected }
                                        Text { visible: row.selected; text: "Current output"; color: Colors.mutedForeground; font.family: Config.font.family; font.pixelSize: Config.font.sm }
                                    }
                                    MouseArea { id: outputArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { Pipewire.preferredDefaultAudioSink = row.modelData; root.outputOpened = false; } }
                                }
                            }
                        }
                    }
                    Text { visible: outputs.implicitHeight === 0; text: "No audio outputs available"; color: Colors.mutedForeground; font.family: Config.font.family; font.pixelSize: Config.font.sm }
                }
            }
        }
    }
}
