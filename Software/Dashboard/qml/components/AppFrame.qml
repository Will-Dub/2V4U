import QtQuick
import QtQuick.Layouts
import Dashboard

// Full-screen app: title bar with a back button, and the speed if the kart moves
Rectangle {
    id: root
    property string title
    default property alias content: body.data
    signal closed

    color: AppTheme.bg

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Title bar
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            color: AppTheme.panel

            RowLayout {
                anchors.fill: parent
                anchors.rightMargin: 20
                spacing: 20

                Item {
                    Layout.preferredWidth: 84
                    Layout.fillHeight: true

                    Slant {
                        anchors.fill: parent
                        anchors.leftMargin: -20     // hides the slanted side
                        color: backArea.pressed ? AppTheme.accent : AppTheme.panelHi
                    }

                    Icon {
                        anchors.centerIn: parent
                        name: "back"
                        size: 28
                    }

                    MouseArea {
                        id: backArea
                        anchors.fill: parent
                        onClicked: root.closed()
                    }
                }

                Txt {
                    Layout.fillWidth: true
                    text: root.title
                    font.family: AppTheme.fontBlack
                    font.pixelSize: 28
                }

                Txt {
                    visible: Kart.faults.length > 0
                    text: Kart.worst ? Kart.worst.name : ""
                    color: Kart.hasFault ? AppTheme.alert : AppTheme.warn
                    font.pixelSize: 18
                }

                Txt {
                    text: Kart.moving ? Math.round(Kart.speed) + " km/h" : Kart.state
                    color: Kart.moving ? AppTheme.text : AppTheme.dim
                    font.pixelSize: 22
                }

                Txt {
                    visible: Kart.demo
                    text: "DEMO"
                    color: AppTheme.warn
                    font.pixelSize: 18
                }
            }
        }

        // Page
        Item {
            id: body
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 16
        }
    }
}
