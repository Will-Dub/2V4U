import QtQuick
import Dashboard

// Half-height sheet that slides up with the apps
Item {
    id: root
    property bool open: false
    signal launch(string app)
    anchors.fill: parent
    visible: sheet.y < 480

    readonly property var apps: [
        {
            id: "battery",
            name: "Battery"
        },
        {
            id: "sprint",
            name: "Sprint",
            icon: "stopwatch"
        },
        {
            id: "trip",
            name: "Trip"
        },
        {
            id: "system",
            name: "System"
        },
        {
            id: "log",
            name: "Log"
        },
        {
            id: "settings",
            name: "Settings"
        }
    ]

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: 0.6 * (1 - (sheet.y - sheet.openY) / (480 - sheet.openY))

        MouseArea {
            anchors.fill: parent
            onClicked: root.open = false
        }
    }

    Rectangle {
        id: sheet
        readonly property real openY: 196
        width: 800
        height: 284
        y: root.open ? openY : 480
        color: AppTheme.panel

        Behavior on y {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }

        Rectangle {
            width: parent.width
            height: 3
            color: AppTheme.accent
        }

        // Drag down to close
        MouseArea {
            anchors.fill: parent
            property real startY
            onPressed: e => startY = e.y
            onPositionChanged: e => {
                if (e.y - startY > 40)
                    root.open = false;
            }
        }

        Grid {
            anchors.centerIn: parent
            columns: 3
            spacing: 12

            Repeater {
                model: root.apps

                Item {
                    id: tile
                    required property var modelData
                    width: 246
                    height: 118

                    Slant {
                        anchors.fill: parent
                        lean: 22
                        color: tileArea.pressed ? AppTheme.accent : AppTheme.panelHi
                    }

                    Icon {
                        x: 40
                        anchors.verticalCenter: parent.verticalCenter
                        name: tile.modelData.icon || tile.modelData.id
                        size: 46
                        color: tileArea.pressed ? AppTheme.bg : AppTheme.accent
                    }

                    Txt {
                        x: 104
                        anchors.verticalCenter: parent.verticalCenter
                        text: tile.modelData.name
                        color: tileArea.pressed ? AppTheme.bg : AppTheme.text
                        font.pixelSize: 26
                    }

                    MouseArea {
                        id: tileArea
                        anchors.fill: parent
                        onClicked: root.launch(tile.modelData.id)
                    }
                }
            }
        }
    }
}
