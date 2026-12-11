import QtQuick
import QtQuick.Controls
import Dashboard

Item {
    id: root

    readonly property int maxLines: 400

    // ANSI color codes -> colors
    readonly property var ansiColors: ({
        "31": "#ff5555", // red    (ERROR)
        "32": "#50fa7b", // green  (INFO)
        "33": "#f1fa8c", // yellow (WARN)
        "36": "#8be9fd", // cyan   (DEBUG)
        "90": "#888888"  // gray
    })

    // Escape HTML, then turn ANSI color codes into <font> tags
    function ansiToHtml(raw) {
        let s = raw.replace(/[\r\n]+$/, "")
        s = s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
        // Keep padded numbers aligned (runs of spaces would collapse)
        s = s.replace(/ {2,}/g, m => "&nbsp;".repeat(m.length))

        let open = false
        s = s.replace(/\x1b\[(\d+)m/g, function (_, code) {
            let out = open ? "</font>" : ""
            open = false
            if (ansiColors[code] !== undefined) {
                out += '<font color="' + ansiColors[code] + '">'
                open = true
            }
            return out
        })
        if (open)
            s += "</font>"
        return s
    }

    // Append incoming log lines
    Connections {
        target: UsbDashReceiver
        function onDebugLogReceived(message) {
            consoleModel.append({ "logText": root.ansiToHtml(message) })

            while (consoleModel.count > root.maxLines)
                consoleModel.remove(0, 1)
        }
    }

    ListModel {
        id: consoleModel
    }

    Column {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 10

        // Toolbar
        Row {
            spacing: 10

            Button {
                text: "Clear"
                onClicked: consoleModel.clear()
            }
            CheckBox {
                id: followBox
                text: "Follow"
                checked: true
                onToggled: if (checked) terminalView.positionViewAtEnd()

                contentItem: Text {
                    text: followBox.text
                    color: AppTheme.colorNeut80
                    font.pixelSize: AppTheme.sizeExtraSmall
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: followBox.indicator.width + followBox.spacing
                }
            }
        }

        // Terminal
        Rectangle {
            width: parent.width
            height: parent.height - y
            color: AppTheme.colorNeut10
            border.color: AppTheme.colorNeut20

            ListView {
                id: terminalView
                anchors.fill: parent
                anchors.margins: 10
                model: consoleModel
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                // Stick to the bottom only while Follow is on
                onContentHeightChanged: {
                    if (followBox.checked && !terminalView.moving)
                        terminalView.positionViewAtEnd()
                }

                // Scrolling up turns Follow off; reaching the bottom turns it back on
                onMovementEnded: followBox.checked = terminalView.atYEnd

                delegate: Text {
                    width: terminalView.width
                    text: logText
                    textFormat: Text.StyledText
                    wrapMode: Text.WrapAnywhere
                    color: AppTheme.colorNeut80
                    font.family: AppTheme.fontMono
                    font.pixelSize: 14
                }

                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }
            }
        }
    }
}
