import QtQuick
import QtQuick.Layouts
import Dashboard

ColumnLayout {
    id: root
    spacing: 0

    component Pedal: ColumnLayout {
        id: pedal
        property string label
        property real value
        property color color
        spacing: 6

        Rectangle {
            Layout.preferredWidth: 22
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignHCenter
            color: AppTheme.panelHi

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: parent.height * pedal.value
                color: pedal.color

                Behavior on height {
                    NumberAnimation {
                        duration: 80
                    }
                }
            }

            // Three dark lines: 25, 50 and 75 %
            ColumnLayout {
                anchors.fill: parent
                uniformCellSizes: true
                spacing: 0

                Repeater {
                    model: 4

                    Item {
                        id: quarter
                        required property int index
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Rectangle {
                            visible: quarter.index < 3
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 2
                            color: AppTheme.bg
                        }
                    }
                }
            }
        }

        Txt {
            text: pedal.label
            color: AppTheme.dim
            font.pixelSize: 14
        }
    }

    RowLayout {
        spacing: 14

        ArcGauge {
            Layout.fillHeight: true
            Layout.preferredWidth: height
            from: -Kart.maxRegenKw
            to: Kart.maxPowerKw
            major: 1
            minors: 2
            origin: 0
            thickness: 10
            labelSize: 16
            value: Kart.powerKw
            color: Kart.powerKw < 0 ? AppTheme.regen : AppTheme.accent

            Column {
                anchors.centerIn: parent

                BigTxt {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Kart.online ? Math.abs(Kart.powerKw).toFixed(1) : "--"
                    font.pixelSize: 74
                }

                Txt {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Kart.powerKw < -0.05 ? "kW regen" : "kW"
                    color: AppTheme.dim
                    font.pixelSize: 18
                }
            }
        }

        RowLayout {
            Layout.topMargin: 28
            Layout.bottomMargin: 28
            spacing: 10

            Pedal {
                label: "BRK"
                value: Kart.d.isBrakePressed ? 1 : 0
                color: AppTheme.alert
            }

            Pedal {
                label: "THR"
                value: Kart.d.throttlePercent / 100
                color: AppTheme.accent
            }
        }
    }

    RowLayout {
        uniformCellSizes: true

        Stat {
            Layout.fillWidth: true
            live: true
            label: "Motor"
            value: Kart.d.motorCurrent.toFixed(0)
            unit: "A"
        }

        Stat {
            Layout.fillWidth: true
            live: true
            label: "Battery"
            value: Kart.d.inputCurrent.toFixed(0)
            unit: "A"
        }

        Stat {
            Layout.fillWidth: true
            live: true
            label: "Voltage"
            value: Kart.d.inputVoltage.toFixed(1)
            unit: "V"
        }
    }
}
