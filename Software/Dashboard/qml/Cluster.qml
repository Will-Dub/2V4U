import QtQuick
import QtQuick.Controls
import Dashboard

// Driving screen: the speed never moves, the right side swipes
Item {
    id: root

    property alias card: cards.currentIndex
    readonly property alias cardCount: cards.count
    property alias sweep: speedDial.sweep

    signal openApps

    SpeedDial {
        id: speedDial
        x: 14
        y: 50
        width: 376
    }

    SwipeView {
        id: cards
        x: 412
        y: 50
        width: 388
        height: 346
        clip: true

        PowerCard {}

        KartCard {}

        TripCard {}
    }

    Row {
        x: 412
        y: 402
        spacing: 4

        Repeater {
            model: ["Power", "Kart", "Trip"]

            Item {
                id: tab
                required property int index
                required property string modelData
                readonly property bool active: cards.currentIndex === index
                width: 119
                height: 24

                Txt {
                    text: tab.modelData
                    color: tab.active ? AppTheme.text : AppTheme.faint
                    font.pixelSize: 15
                }

                Rectangle {
                    y: 21
                    width: parent.width
                    height: 3
                    color: tab.active ? AppTheme.accent : AppTheme.panelHi
                }

                MouseArea {
                    anchors {
                        fill: parent
                        topMargin: -8
                        bottomMargin: -4
                    }
                    onClicked: cards.currentIndex = tab.index
                }
            }
        }
    }

    BottomBar {
        y: 432
        width: parent.width
        onOpenApps: root.openApps()
    }
}
