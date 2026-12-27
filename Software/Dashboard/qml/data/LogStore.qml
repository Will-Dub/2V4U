pragma Singleton

import QtQuick
import Dashboard

// Keeps the last VCU messages, even when the Log app is closed
Item {
    id: root

    readonly property int maxLines: 400
    readonly property ListModel lines: ListModel {}

    // ANSI color codes sent by the VCU logger
    readonly property var ansiColors: ({
            "31": "#ff5555",
            "32": "#4CD964",
            "33": "#FFB400",
            "36": "#35C6F4",
            "90": "#6B7178"
        })

    Connections {
        target: UsbDashReceiver

        function onDebugLogReceived(message) {
            root.lines.append({
                "line": root.toHtml(message)
            });
            if (root.lines.count > root.maxLines)
                root.lines.remove(0, root.lines.count - root.maxLines);
        }
    }

    // Escape HTML, then turn the ANSI color codes into <font> tags
    function toHtml(raw) {
        let text = raw.replace(/[\r\n]+$/, "");
        text = text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
        text = text.replace(/ {2,}/g, spaces => "&nbsp;".repeat(spaces.length));

        let isOpen = false;
        text = text.replace(/\x1b\[(\d+)m/g, (_, code) => {
            const close = isOpen ? "</font>" : "";
            isOpen = ansiColors[code] !== undefined;
            return isOpen ? close + '<font color="' + ansiColors[code] + '">' : close;
        });
        return isOpen ? text + "</font>" : text;
    }
}
