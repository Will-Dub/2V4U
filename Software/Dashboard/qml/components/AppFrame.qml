import QtQuick
import Dashboard

// Full-screen app: title bar with a back button, and the speed if the kart moves
Rectangle {
    id: root
    property string title
    default property alias content: body.data
    signal closed

    width: 800
    height: 480
    color: AppTheme.bg

    Rectangle {
        width: 800
        height: 56
        color: AppTheme.panel

        Slant {
            x: -20
            width: 104
            height: 56
            color: backArea.pressed ? AppTheme.accent : AppTheme.panelHi
        }

        Icon {
            x: 24
            y: 14
            name: "back"
            size: 28
        }

        MouseArea {
            id: backArea
            width: 100
            height: 56
            onClicked: root.closed()
        }

        Txt {
            x: 104
            anchors.verticalCenter: parent.verticalCenter
            text: root.title
            font.family: AppTheme.fontBlack
            font.pixelSize: 28
        }

        Row {
            anchors {
                right: parent.right
                rightMargin: 20
                verticalCenter: parent.verticalCenter
            }
            spacing: 20

            Txt {
                visible: Kart.faults.length > 0
                text: Kart.worst ? Kart.worst.name : ""
                color: Kart.hasFault ? AppTheme.alert : AppTheme.warn
                font.pixelSize: 18
                anchors.verticalCenter: parent.verticalCenter
            }

            Txt {
                text: Kart.moving ? Math.round(Kart.speed) + " km/h" : Kart.state
                color: Kart.moving ? AppTheme.text : AppTheme.dim
                font.pixelSize: 22
                anchors.verticalCenter: parent.verticalCenter
            }

            Txt {
                visible: Kart.demo
                text: "DEMO"
                color: AppTheme.warn
                font.pixelSize: 18
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    Item {
        id: body
        y: 56
        width: 800
        height: 424
    }
}
