import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import qs.services
import qs.config
import qs.colors

ShellRoot {

    GlobalShortcut {
        name: "toggle-lyrics"

        onPressed: {
            Config.general.showLyrics = !Config.general.showLyrics;
        }
    }

    PanelWindow {// qmllint disable uncreatable-type
        id: root
        visible: Config.general.showLyrics

        exclusiveZone: 0
        mask: Region {
            // Keeps the window click-through whenever there is nothing to show.
            item: root.hasLyric && !root.lifted ? hoverZone : null
        }
        color: "transparent"

        readonly property int padV: 10
        readonly property int padH: 10
        readonly property int liftPx: 48

        property bool lifted: false
        readonly property bool hovered: hasLyric && lifted
        onHasLyricChanged: if (!hasLyric) lifted = false

        // Once lifted, leave the input region empty so the exposed application
        // receives clicks. Track the pointer through Hyprland until it leaves.
        Timer {
            interval: 100
            repeat: true
            running: root.lifted && root.hasLyric
            onTriggered: if (!cursorQuery.running) cursorQuery.running = true
        }
        Process {
            id: cursorQuery
            command: ["hyprctl", "cursorpos"]
            stdout: StdioCollector {
                onStreamFinished: {
                    const match = text.trim().match(/^(-?\d+)\s*,\s*(-?\d+)/);
                    if (!match || !root.screen) return;
                    const x = Number(match[1]) - root.screen.x;
                    const y = Number(match[2]) - root.screen.y;
                    const bottom = root.screen.height;
                    const left = root.padH;
                    if (x < left || x > left + hoverZone.width ||
                        y < bottom - lyricCol.implicitHeight - root.padV * 2 - root.liftPx || y > bottom)
                        root.lifted = false;
                }
            }
        }

        implicitWidth: Config.sizes.maxLyricsOverlayWidth
        // Hovering grows the window upwards (the bottom edge is pinned), lifting the
        // lyric pill off the screen edge and revealing what is behind it.
        implicitHeight: hasLyric ? (lyricCol.implicitHeight + padV * 2 + (hovered ? liftPx : 0)) : 0

        anchors {
            bottom: true
            left: true
            right: true
        }

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "lyrics-panel"

        readonly property bool hasLyric: lrc.currentLyric.length > 0
        readonly property int lyricsPixelSize: Config.font.lg

        Behavior on height {
            NumberAnimation {
                duration: 280
                easing.type: Easing.OutCubic
            }
        }

        Lyrics {
            id: lrc
            musicDir: Config.general.musicDir
            lyricsDir: Config.general.lyricsDir
        }

        Item {
            id: content
            anchors.fill: parent
            anchors.leftMargin: root.padH
            anchors.rightMargin: root.padH
            anchors.topMargin: root.padV
            anchors.bottomMargin: root.padV

            opacity: root.hasLyric ? 1 : 0
            visible: root.height > 1

            Behavior on opacity {
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.OutCubic
                }
            }

            // Hover target: stays put while the window grows, so the pointer never
            // leaves the region mid-animation (which would cause hover flicker).
            Item {
                id: hoverZone
                anchors.left: parent.left
                anchors.top: parent.top
                height: parent.height
                width: Math.max(textContainer.width, 1)

                HoverHandler {
                    id: hoverHandler
                    onHoveredChanged: if (hovered) root.lifted = true
                }
            }

            Column {
                id: lyricCol
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                spacing: 6

                Item {
                    id: lineBox
                    width: parent.width
                    height: Math.max(currentLyric.implicitHeight, root.lyricsPixelSize * 1.4)

                    property string displayed: ""
                    property string pending: lrc.currentLyric

                    onPendingChanged: {
                        if (pending === displayed)
                            return;
                        if (swapAnim.running)
                            swapAnim.stop();
                        swapAnim.restart();
                    }

                    Rectangle {
                        id: textContainer
                        width: currentLyric.width + 12
                        height: parent.height
                        color: Qt.alpha(Colors.tertiaryContainer, 0.9)
                        anchors.left: parent.left
                        radius: Config.rounding.xs

                        Behavior on width {
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                        }

                        Text {
                            id: currentLyric
                            font.family: Config.font.family
                            font.pixelSize: root.lyricsPixelSize
                            color: Colors.tertiaryContainerText
                            wrapMode: Text.WordWrap
                            text: lineBox.displayed
                            transformOrigin: Item.Left
                            anchors.verticalCenter: parent.verticalCenter
                            opacity: 1
                            scale: 1
                            transform: Translate {
                                id: lyricShift
                                y: 0
                                x: 6
                            }

                            layer.enabled: true

                            Behavior on font.pixelSize {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                    }
                    SequentialAnimation {
                        id: swapAnim

                        ParallelAnimation {
                            NumberAnimation {
                                target: currentLyric
                                property: "opacity"
                                to: 0
                                duration: 140
                                easing.type: Easing.InCubic
                            }
                            NumberAnimation {
                                target: lyricShift
                                property: "y"
                                to: -12
                                duration: 140
                                easing.type: Easing.InCubic
                            }
                            NumberAnimation {
                                target: currentLyric
                                property: "scale"
                                to: 0.94
                                duration: 140
                                easing.type: Easing.InCubic
                            }
                        }

                        ScriptAction {
                            script: {
                                lineBox.displayed = lineBox.pending;
                                lyricShift.y = 14;
                                currentLyric.scale = 0.94;
                            }
                        }

                        ParallelAnimation {
                            NumberAnimation {
                                target: currentLyric
                                property: "opacity"
                                to: 1
                                duration: 220
                                easing.type: Easing.OutCubic
                            }
                            NumberAnimation {
                                target: lyricShift
                                property: "y"
                                to: 0
                                duration: 240
                                easing.type: Easing.OutCubic
                            }
                            NumberAnimation {
                                target: currentLyric
                                property: "scale"
                                to: 1
                                duration: 240
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    Component.onCompleted: lineBox.displayed = lrc.currentLyric
                }
            }
        }
    }
}
