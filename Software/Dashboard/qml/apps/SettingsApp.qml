import QtQuick
import QtQuick.Layouts
import Dashboard

AppFrame {
    id: root
    title: "Settings"

    component Line: ColumnLayout {
        id: line
        property string name
        property string note
        default property alias control: holder.data
        spacing: 0

        RowLayout {
            Layout.preferredHeight: 74

            ColumnLayout {
                spacing: -2

                Txt {
                    text: line.name
                    font.pixelSize: 22
                }

                Txt {
                    Layout.fillWidth: true
                    text: line.note
                    color: AppTheme.dim
                    font.family: AppTheme.fontMedium
                }
            }

            Row {
                id: holder
                spacing: 2
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: AppTheme.line
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Line {
            name: "Colour"
            note: "Accent of the whole dash"

            Repeater {
                model: Kart.accents

                Slant {
                    required property int index
                    required property string modelData
                    width: 74
                    height: 44
                    color: modelData
                    border: Kart.accentIndex === index ? AppTheme.text : "transparent"

                    Rectangle {
                        visible: Kart.accentIndex === parent.index
                        anchors.centerIn: parent
                        width: 12
                        height: 12
                        radius: 6
                        color: AppTheme.bg
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: Kart.accentIndex = parent.index
                    }
                }
            }
        }

        Line {
            name: "Rear sprocket"
            note: "Teeth on the axle. Wrong value = wrong speed"

            Repeater {
                model: [15, 16, 18]

                PushButton {
                    required property int modelData
                    width: 92
                    text: modelData
                    selected: Kart.rearTeeth === modelData
                    onClicked: Kart.rearTeeth = modelData
                }
            }
        }

        Line {
            name: "Demo drive"
            note: UsbDashReceiver.isConnected ? "Off while the VCU is connected" : "Fake data, to show the dash without the kart"

            PushButton {
                width: 92
                text: "Off"
                selected: !Kart.demo
                onClicked: Kart.demo = false
            }

            PushButton {
                width: 92
                text: "On"
                selected: Kart.demo
                opacity: UsbDashReceiver.isConnected ? 0.35 : 1
                onClicked: if (!UsbDashReceiver.isConnected)
                    Kart.demo = true
            }
        }

        Line {
            name: "Sprint records"
            note: "Erases the best time of 0-20, 0-30 and 0-40"

            PushButton {
                width: 120
                text: "Erase"
                onClicked: SprintTimer.clearRecords()
            }
        }

        Item {
            Layout.fillHeight: true
        }

        Txt {
            text: "2V4U dash"
            color: AppTheme.faint
        }
    }
}
