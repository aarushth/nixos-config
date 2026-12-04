import QtQuick

import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Io
import Qt5Compat.GraphicalEffects
import "../../config"

RowLayout {
    id: root
    property int boxSize: Boxes.boxSize
    property int rows: 4
    required property string activeWsName
    Layout.preferredHeight: parent.height
    spacing: 0
    Repeater {
        model: Hyprland.workspaces
        delegate: Item {
            id: wsBound
            required property var modelData
            property var ws: modelData
            property var liveToplevels: ws.toplevels.values.filter(toplevel => toplevel.wayland !== null)
            property var cols: (liveToplevels.length * 3) + 1
            property var w: (cols) * root.boxSize
            property var totalBoxes: cols * 4
            property var boxes: Boxes.getBoxes(totalBoxes)
            Layout.preferredHeight: parent.height
            Layout.preferredWidth: w
            property int revealInd: root.activeWsName == ws.name ? 0 : totalBoxes
            property int mouseRevealInd: mouse.containsMouse ? 0 : totalBoxes
            visible: liveToplevels.length > 0
            Behavior on revealInd {
                NumberAnimation {
                    duration: 200
                }
            }
            Behavior on mouseRevealInd {
                NumberAnimation {
                    duration: 200
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                readonly property var process: Process {
                    command: ["hyprctl", "dispatch", `hl.dsp.focus({ workspace = "${wsBound.ws.name}", on_current_monitor = true})`]
                }
                onClicked: process.startDetached()
            }

            Grid {
                id: grid
                anchors.fill: parent
                columns: wsBound.cols
                rows: 4
                Repeater {
                    model: wsBound.totalBoxes
                    delegate: Rectangle {
                        required property int index
                        width: root.boxSize
                        height: root.boxSize
                        property int idx: wsBound.boxes[index] ?? 0
                        color: (idx < wsBound.mouseRevealInd) ? Theme.accentPurple : Theme.accentPurpleHover
                        opacity: (idx < wsBound.revealInd) ? 1 : 0
                    }
                }
            }
            Item {
                id: iconContainer
                anchors.fill: parent
                Text {
                    id: iconsText
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                    height: root.boxSize * 3
                    text: wsBound.liveToplevels.map(toplevel => Icons.get(toplevel.wayland?.appId, toplevel.title) ?? "").join(" ")
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: root.boxSize * 2 - 2
                    color: Theme.accentPurple
                    font.family: Theme.fontIcon
                }
                Text {
                    anchors {
                        bottom: parent.bottom
                        left: parent.left
                        right: parent.right
                        bottomMargin: 1
                    }
                    color: Theme.accentPurple
                    text: wsBound.ws.name
                    font.family: Theme.fontFancy
                    font.bold: true
                    font.pixelSize: 14
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignTop
                }
            }
            ShaderEffectSource {
                id: gridTexture
                anchors.fill: parent
                sourceItem: grid
                hideSource: true
                visible: false
            }
            ShaderEffectSource {
                id: iconTexture
                anchors.fill: parent
                sourceItem: iconContainer
                hideSource: true
                visible: false
            }
            OpacityMask {
                anchors.fill: parent
                source: gridTexture
                maskSource: iconTexture
                invert: true
            }
            OpacityMask {
                anchors.fill: parent
                source: iconTexture
                maskSource: gridTexture
                invert: true
            }
        }
    }
}
