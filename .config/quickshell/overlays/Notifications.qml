import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import qs.config
import qs.colors

Scope {
    NotificationServer {
        id: server
        onNotification: notification => {
            notification.tracked = true;
            hideTimer.restart();
        }
    }

    Timer {
        id: hideTimer
        interval: 6000
        onTriggered: {
            for (let i = server.trackedNotifications.values.length - 1; i >= 0; --i)
                server.trackedNotifications.values[i].expire();
        }
    }

    PanelWindow {
        anchors { top: true; left: true; right: true }
        margins.top: 18
        exclusiveZone: 0
        implicitWidth: 380
        implicitHeight: stack.implicitHeight
        color: "transparent"
        visible: server.trackedNotifications.values.length > 0

        Column {
            id: stack
            width: Math.min(380, parent.width - 24)
            anchors.horizontalCenter: parent.horizontalCenter
            y: 0
            spacing: Config.spacing.md
            Repeater {
                model: server.trackedNotifications
                delegate: Rectangle {
                    required property var modelData
                    width: stack.width
                    implicitHeight: content.implicitHeight + 24
                    radius: Config.rounding.md
                    color: Qt.alpha(Colors.background, Config.appearance.popupOpacity)
                    border.color: Colors.outlineVariant

                    RowLayout {
                        id: content
                        anchors { fill: parent; margins: 12 }
                        spacing: 10
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text { text: modelData.appName || "Notification"; color: Colors.primary; font.family: Config.font.family; font.pixelSize: Config.font.sm; elide: Text.ElideRight }
                            Text { Layout.fillWidth: true; text: modelData.summary; color: Colors.foreground; font.family: Config.font.family; font.pixelSize: Config.font.base; font.bold: true; wrapMode: Text.Wrap }
                            Text { Layout.fillWidth: true; visible: modelData.body.length > 0; text: modelData.body; color: Colors.mutedForeground; font.family: Config.font.family; font.pixelSize: Config.font.sm; wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight }
                        }
                        Text {
                            text: "×"; color: Colors.mutedForeground; font.pixelSize: 20
                            MouseArea { anchors.fill: parent; onClicked: modelData.dismiss() }
                        }
                    }
                    MouseArea { anchors.fill: parent; z: -1; onClicked: modelData.dismiss() }
                }
            }
        }
    }
}
