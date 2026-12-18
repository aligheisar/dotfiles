import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.colors
import qs.config

Item {
    id: root
    implicitWidth: Config.sizes.button
    implicitHeight: Config.sizes.button
    property var adapter: Bluetooth.defaultAdapter
    property bool opened: false
    property double lastClosed: 0
    property real anchorX: 0
    property bool anchorBottom: false

    function toggle() {
        if (opened) { opened = false; return; }
        if (Date.now() - lastClosed < 300) return;
        var w = root.QsWindow.window;
        var p = root.mapToItem(null, 0, 0);
        anchorX = (w ? w.width : p.x + root.width) - p.x + Config.spacing.sm - 1;
        anchorBottom = w && p.y + root.height / 2 > w.height / 2;
        opened = true;
    }
    onOpenedChanged: {
        if (opened) {
            hideTimer.stop();
            popup.visible = true;
            if (adapter && adapter.enabled) adapter.discovering = true;
        } else {
            lastClosed = Date.now();
            if (adapter && adapter.discovering) adapter.discovering = false;
            hideTimer.restart();
        }
    }
    Timer { id: hideTimer; interval: 100; onTriggered: popup.visible = false }

    BluetoothIcon {
        anchors.centerIn: parent
        width: 16; height: 18
        iconColor: root.adapter && root.adapter.enabled ? Colors.foreground : Colors.mutedForeground
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggle() }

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
        implicitHeight: panel.implicitHeight
        color: "transparent"
        visible: false
        grabFocus: true
        onVisibleChanged: if (!visible && root.opened) root.opened = false

        FocusScope {
            id: panel
            anchors.fill: parent
            focus: true
            implicitHeight: card.implicitHeight
            Keys.onEscapePressed: root.opened = false

            Rectangle {
                id: card
                width: parent.width
                implicitHeight: content.implicitHeight + Config.spacing.xl * 2
                radius: Config.rounding.sm
                color: Qt.alpha(Colors.background, Config.appearance.popupOpacity)
                border.color: Colors.outlineVariant
                opacity: root.opened ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 80 } }

                Column {
                    id: content
                    x: Config.spacing.xl; y: Config.spacing.xl
                    width: parent.width - Config.spacing.xl * 2
                    spacing: Config.spacing.lg
                    Item {
                        width: parent.width; height: 44
                        BluetoothIcon { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; width: 22; height: 25 }
                        Column {
                            anchors.left: parent.left; anchors.leftMargin: 44
                            anchors.verticalCenter: parent.verticalCenter
                            Text { text: "Bluetooth"; color: Colors.foreground; font.family: Config.font.family; font.pixelSize: Config.font.md; font.bold: true }
                            Text { text: !root.adapter ? "No adapter found" : root.adapter.enabled ? "On" : "Off"; color: Colors.mutedForeground; font.family: Config.font.family; font.pixelSize: Config.font.sm }
                        }
                        Rectangle {
                            visible: !!root.adapter
                            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                            width: 44; height: 24; radius: 12
                            color: root.adapter && root.adapter.enabled ? Colors.primary : Colors.surfaceHighest
                            border.color: root.adapter && root.adapter.enabled ? Colors.primary : Colors.outline
                            Rectangle { width: 18; height: 18; radius: 9; y: 3; x: root.adapter && root.adapter.enabled ? 23 : 3; color: root.adapter && root.adapter.enabled ? Colors.primaryText : Colors.outline; Behavior on x { NumberAnimation { duration: 120 } } }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.adapter.enabled = !root.adapter.enabled; } }
                        }
                    }
                    Rectangle { width: parent.width; height: 1; color: Colors.outlineVariant; visible: root.adapter && root.adapter.enabled }
                    Text { visible: root.adapter && root.adapter.enabled; text: "Devices"; color: Colors.mutedForeground; font.family: Config.font.family; font.pixelSize: Config.font.sm }
                    Flickable {
                        width: parent.width
                        height: Math.min(deviceColumn.implicitHeight, 300)
                        contentHeight: deviceColumn.implicitHeight
                        clip: true
                        visible: root.adapter && root.adapter.enabled
                        Column {
                            id: deviceColumn
                            width: parent.width
                            Repeater {
                                model: root.adapter ? root.adapter.devices : null
                                delegate: Item {
                                    id: row
                                    required property var modelData
                                    width: deviceColumn.width; height: 46
                                    Rectangle { anchors.fill: parent; radius: Config.rounding.sm; color: area.containsMouse ? Qt.alpha(Colors.surfaceHighest, 0.6) : "transparent" }
                                    BluetoothIcon { x: 12; anchors.verticalCenter: parent.verticalCenter; width: 13; height: 15; iconColor: row.modelData.connected ? Colors.primary : Colors.foreground }
                                    Column {
                                        x: 44; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 110
                                        Text { width: parent.width; elide: Text.ElideRight; text: row.modelData.name || row.modelData.address; color: row.modelData.connected ? Colors.primary : Colors.foreground; font.family: Config.font.family; font.pixelSize: Config.font.base; font.bold: row.modelData.connected }
                                        Text { width: parent.width; elide: Text.ElideRight; text: row.modelData.pairing ? "Pairing…" : row.modelData.state === BluetoothDeviceState.Connecting ? "Connecting…" : row.modelData.state === BluetoothDeviceState.Disconnecting ? "Disconnecting…" : row.modelData.connected ? "Connected · click to disconnect" : row.modelData.paired ? "Paired" : "Click to pair"; color: Colors.mutedForeground; font.family: Config.font.family; font.pixelSize: Config.font.sm }
                                    }
                                    MouseArea { id: area; anchors.fill: parent; anchors.rightMargin: row.modelData.paired ? 65 : 0; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { if (row.modelData.connected) row.modelData.disconnect(); else if (row.modelData.paired) row.modelData.connect(); else row.modelData.pair(); } }
                                    Text {
                                        visible: row.modelData.paired && !row.modelData.connected
                                        anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                                        text: "Forget"; color: forgetArea.containsMouse ? Colors.error : Colors.mutedForeground; font.family: Config.font.family; font.pixelSize: Config.font.sm
                                        MouseArea { id: forgetArea; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: row.modelData.forget() }
                                    }
                                }
                            }
                        }
                    }
                    Text { visible: root.adapter && root.adapter.enabled && deviceColumn.implicitHeight === 0; text: "Searching for devices…"; color: Colors.mutedForeground; font.family: Config.font.family; font.pixelSize: Config.font.sm }
                }
            }
        }
    }
    Connections {
        target: root.adapter
        function onEnabledChanged() { if (root.opened && root.adapter.enabled) root.adapter.discovering = true; }
    }
}
