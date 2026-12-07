import QtQuick
import Quickshell.Io
import Quickshell

QtObject {
    id: button
    required property string command
    required property string text
    required property string icon

    readonly property var process: Process {
        command: ["sh", "-c", button.command]
    }

    function exec() {
        process.startDetached();
    }
}
