import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Dashboard

// Driving screen: the speed never moves, the right side swipes
ColumnLayout {
    id: root

    property alias card: cards.currentIndex
    readonly property alias cardCount: cards.count
    property alias sweep: speedDial.sweep

    signal openApps
    signal openFaults

    spacing: 0

    StatusBar {
        Layout.fillWidth: true
        Layout.preferredHeight: 44
        onOpenFaults: root.openFaults()
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.margins: 6
        Layout.leftMargin: 14
        Layout.rightMargin: 20
        spacing: 22

        SpeedDial {
            id: speedDial
            Layout.fillHeight: true
            Layout.preferredWidth: height
        }

        ColumnLayout {
            spacing: 6

            SwipeView {
                id: cards
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                PowerCard {}

                KartCard {}

                TripCard {}
            }

            // Tabs
            RowLayout {
                spacing: 4
                uniformCellSizes: true

                Repeater {
                    model: ["Power", "Kart", "Trip"]

                    ColumnLayout {
                        id: tab
                        required property int index
                        required property string modelData
                        readonly property bool active: cards.currentIndex === index
                        spacing: 0

                        TapHandler {
                            margin: 8
                            onTapped: cards.currentIndex = tab.index
                        }

                        Txt {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 21
                            text: tab.modelData
                            color: tab.active ? AppTheme.text : AppTheme.faint
                            font.pixelSize: 15
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 3
                            color: tab.active ? AppTheme.accent : AppTheme.panelHi
                        }
                    }
                }
            }
        }
    }

    BottomBar {
        Layout.fillWidth: true
        Layout.preferredHeight: 48
        onOpenApps: root.openApps()
    }
}
