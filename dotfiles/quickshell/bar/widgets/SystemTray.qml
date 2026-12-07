import QtQuick
import Quickshell
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import Quickshell.Hyprland
import "../../config"
import "../../components"

Rectangle {
    id: tray
    required property var window
    property var boxSize: Boxes.boxSize
    implicitWidth: gridOuter.implicitWidth
    implicitHeight: parent.height
    color: Theme.accentPurple

    property var boxes: []
    Component.onCompleted: boxes = Boxes.getBoxes(4)

    GridLayout {
        id: gridOuter
        anchors.fill: parent
        rows: 2
        rowSpacing: 0
        columnSpacing: 0
        flow: GridLayout.TopToBottom
        Layout.preferredHeight: parent.height
        // Submenu navigation: the popup shows one menu level at a time.
        // Each level gets its own QsMenuOpener because an opener releases its
        // previous menu when re-pointed, and for tray (DBus) menus releasing a
        // menu deletes its children, including the submenu being entered.
        // Keeping every level on the path open avoids that. Three levels
        // (top + two submenus) covers any real tray menu.
        QsMenuOpener {
            id: menuOpener
        }
        QsMenuOpener {
            id: subOpener1
        }
        QsMenuOpener {
            id: subOpener2
        }
        readonly property var openers: [menuOpener, subOpener1, subOpener2]
        property var rootMenu: null
        property int depth: 0 // 0 = top level
        readonly property var currentOpener: openers[depth]
        function openMenu(menu) {
            // release deepest first so parents outlive their children
            subOpener2.menu = null;
            subOpener1.menu = null;
            depth = 0;
            rootMenu = menu;
            menuOpener.menu = menu;
        }
        function enterSubmenu(entry) {
            if (depth + 1 >= openers.length)
                return;
            openers[depth + 1].menu = entry;
            depth = depth + 1;
            Qt.callLater(popupRoot.selectByDefault);
        }
        function leaveSubmenu() {
            if (depth === 0)
                return;
            depth = depth - 1;
            openers[depth + 1].menu = null;
            Qt.callLater(popupRoot.selectByDefault);
        }
        HyprlandFocusGrab {
            id: grab
            windows: [popup]
            active: popup.backingWindowVisible
            onCleared: popup.visible = false
        }
        PopupWindow {
            id: popup
            implicitWidth: Math.max(popupRoot.implicitWidth, 1)
            implicitHeight: Math.max(popupRoot.implicitHeight, 1)
            visible: false
            onVisibleChanged: {
                if (visible) {
                    popupRoot.selectByDefault();
                } else if (gridOuter.depth > 0) {
                    // reopen at the top level next time
                    gridOuter.openMenu(gridOuter.rootMenu);
                }
            }
            anchor {
                window: tray.window
                item: tray
                edges: Edges.Top
                gravity: Edges.Top
            }
            PopupMenu {
                id: popupRoot
                onDismiss: popup.visible = false
                PopupItem {
                    visible: gridOuter.depth > 0
                    hoverEnabled: visible
                    keepsOpen: true
                    text: "‹  Back"
                    onClicked: gridOuter.leaveSubmenu()
                    Layout.fillWidth: true
                }
                PopupItem {
                    visible: gridOuter.depth > 0
                    isSeparator: true
                    Layout.fillWidth: true
                }
                Repeater {
                    model: gridOuter.currentOpener.children
                    delegate: PopupItem {
                        required property int index
                        required property var modelData
                        isSeparator: modelData.isSeparator
                        emphasized: modelData.enabled
                        hoverEnabled: modelData.enabled
                        icon: modelData.icon
                        // tick for checked checkbox/radio entries, arrow for submenus
                        text: (modelData.buttonType !== QsMenuButtonType.None
                                ? (modelData.checkState === Qt.Checked ? "✓  " : "    ") : "")
                            + modelData.text
                            + (modelData.hasChildren ? "  ›" : "")
                        keepsOpen: modelData.hasChildren
                        onClicked: {
                            if (modelData.hasChildren) {
                                gridOuter.enterSubmenu(modelData);
                            } else {
                                modelData.triggered();
                                popup.visible = false;
                            }
                        }
                        Layout.fillWidth: true
                    }
                }
            }
        }
        Repeater {
            id: iconRepeater
            model: SystemTray.items
            delegate: Item {
                id: trayItem
                width: boxSize * 2
                height: boxSize * 2
                Grid {
                    id: grid
                    anchors.fill: parent
                    columns: 2
                    rows: 2
                    property int revealInd: mouse.containsMouse ? boxes.length : 0
                    Behavior on revealInd {
                        NumberAnimation {
                            duration: 200
                        }
                    }
                    Repeater {
                        model: 4
                        delegate: Rectangle {
                            required property int index
                            width: boxSize
                            height: boxSize
                            property int idx: boxes[index]
                            color: (idx < grid.revealInd) ? Theme.accentPurpleHover : Theme.accentPurple
                        }
                    }
                }
                Image {
                    source: modelData.icon
                    anchors.centerIn: parent
                    width: boxSize * 1.2
                    height: boxSize * 1.2
                    asynchronous: true
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            if (gridOuter.rootMenu != modelData.menu) {
                                gridOuter.openMenu(modelData.menu);
                                popup.visible = true;
                            } else {
                                popup.visible = !popup.visible;
                            }
                        } else if (mouse.button === Qt.LeftButton) {
                            modelData.activate();
                        } else if (mouse.button === Qt.MiddleButton) {
                            modelData.secondaryActivate();
                        }
                    }
                }
            }
        }
    }
}
