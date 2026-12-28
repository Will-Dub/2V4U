import QtQuick
import QtQuick.Layouts
import Dashboard

// Half-height sheet that slides up with the apps
Item {
    id: root
    property bool open: false
    signal launch(string app)
    visible: slide > 0

    // Slide: 0 = hidden under the screen, 1 = fully shown
    property real slide: open ? 1 : 0

    Behavior on slide {
        NumberAnimation {
            duration: 220
            easing.type: Easing.OutCubic
        }
    }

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
        opacity: 0.6 * root.slide

        MouseArea {
            anchors.fill: parent
            onClicked: root.open = false
        }
    }

    Rectangle {
        id: sheet
        width: parent.width
        height: 284
        y: root.height - height * root.slide
        color: AppTheme.panel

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

        GridLayout {
            anchors.fill: parent
            anchors.margins: 18
            columns: 3
            columnSpacing: 12
            rowSpacing: 12
            uniformCellWidths: true
            uniformCellHeights: true

            Repeater {
                model: root.apps

                Slant {
                    id: tile
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    lean: 22
                    color: tileArea.pressed ? AppTheme.accent : AppTheme.panelHi

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 40
                        spacing: 18

                        Icon {
                            name: tile.modelData.icon || tile.modelData.id
                            size: 46
                            color: tileArea.pressed ? AppTheme.bg : AppTheme.accent
                        }

                        Txt {
                            Layout.fillWidth: true
                            text: tile.modelData.name
                            color: tileArea.pressed ? AppTheme.bg : AppTheme.text
                            font.pixelSize: 26
                        }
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
