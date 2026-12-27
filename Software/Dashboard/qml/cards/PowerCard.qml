import QtQuick
import Dashboard

Item {
    id: root

    component Pedal: Column {
        id: pedal
        property string label
        property real value
        property color color
        spacing: 6

        Rectangle {
            width: 22
            height: 196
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

            Repeater {
                model: 3

                Rectangle {
                    required property int index
                    y: parent.height * (index + 1) / 4
                    width: parent.width
                    height: 2
                    color: AppTheme.bg
                }
            }
        }

        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: pedal.label
            color: AppTheme.dim
            font.pixelSize: 14
        }
    }

    ArcGauge {
        id: dial
        x: 0
        y: 2
        width: 284
        from: -Kart.maxRegenKw
        to: Kart.maxPowerKw
        major: 1
        minors: 2
        origin: 0
        startAngle: 135
        sweepAngle: 270
        thickness: 10
        labelSize: 16
        value: Kart.powerKw
        color: Kart.powerKw < 0 ? AppTheme.regen : AppTheme.accent

        Txt {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -8
            text: Kart.online ? Math.abs(Kart.powerKw).toFixed(1) : "--"
            font.family: AppTheme.fontBlack
            font.pixelSize: 74
        }

        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 176
            text: Kart.powerKw < -0.05 ? "kW regen" : "kW"
            color: AppTheme.dim
            font.pixelSize: 18
        }
    }

    Row {
        x: 306
        y: 30
        spacing: 16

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

    Row {
        x: 14
        y: 272
        spacing: 8

        Stat {
            width: 92
            live: true
            label: "Motor"
            value: Kart.d.motorCurrent.toFixed(0)
            unit: "A"
        }

        Stat {
            width: 92
            live: true
            label: "Battery"
            value: Kart.d.inputCurrent.toFixed(0)
            unit: "A"
        }

        Stat {
            width: 92
            live: true
            label: "Voltage"
            value: Kart.d.inputVoltage.toFixed(1)
            unit: "V"
        }
    }
}
