import QtQuick
import Dashboard

Item {
    id: root

    // Kart setup (edit to match the real kart)
    property int polePairs: 5             // QS120: 5 pole pairs (VESC sends ERPM)
    property real gearRatio: 2.35 * 18 / 12   // gearbox x chain (rear / front teeth)
    property real wheelDiameterM: 0.28    // rear wheel diameter in metres
    property real maxPowerKw: 5.0         // full scale of the power bar

    // Values computed from the VCU data
    readonly property var d: UsbDashReceiver.dashData
    readonly property real motorRpm: Math.abs(d.rpm) / polePairs
    readonly property real speedKmh: motorRpm / gearRatio * Math.PI * wheelDiameterM * 60 / 1000
    readonly property real powerKw: d.inputVoltage * d.inputCurrent / 1000
    readonly property real battTempMax: {
        let m = -99
        for (let i = 0; i < d.packTemperatures.length; i++) {
            const t = d.packTemperatures[i]
            if (!isNaN(t))      // missing sensors come in as NaN
                m = Math.max(m, t)
        }
        return m
    }
    readonly property bool hasAlert: d.activeFaults.length > 0
    readonly property bool hasFault: {
        for (let i = 0; i < d.activeFaults.length; i++)
            if (d.activeFaults[i].isFault) return true
        return false
    }

    // Fault / warning banner
    Rectangle {
        id: banner
        z: 10
        visible: root.hasAlert
        anchors.top: root.top
        anchors.topMargin: 6
        anchors.horizontalCenter: root.horizontalCenter
        width: bannerText.implicitWidth + 40
        height: 30
        radius: height / 2

        readonly property color tone: root.hasFault ? AppTheme.colorAlert : AppTheme.colorWarn
        color: Qt.alpha(tone, 0.18)
        border.color: tone
        border.width: 1

        property real pulse: 1
        opacity: root.hasFault ? pulse : 1
        SequentialAnimation on pulse {
            running: root.hasFault
            loops: Animation.Infinite
            NumberAnimation { to: 0.5; duration: 400 }
            NumberAnimation { to: 1.0; duration: 400 }
        }

        Text {
            id: bannerText
            anchors.centerIn: parent
            color: banner.tone
            font.family: AppTheme.fontMono
            font.pixelSize: AppTheme.sizeSmall
            font.bold: true
            text: {
                if (!root.hasAlert) return ""
                const first = root.d.activeFaults[0]
                const more = root.d.activeFaults.length > 1 ? "  +" + (root.d.activeFaults.length - 1) : ""
                return (first.isFault ? "FAULT  " : "WARNING  ") + first.name + more
            }
        }
    }

    // Gauges + centre column
    Item {
        id: gaugeContainer
        anchors {
            top: root.top
            left: root.left
            right: root.right
            bottom: separator.top
        }

        readonly property real gaugeSize: Math.min(285, height + 30)

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            // The gauges are open at the bottom, so their drawn part sits above
            // their centre. Push down a little so the visible part is centred.
            anchors.verticalCenterOffset: gaugeContainer.gaugeSize * 0.07
            spacing: 18

            SpeedGauge {
                width: gaugeContainer.gaugeSize
                height: gaugeContainer.gaugeSize
                speedValue: root.speedKmh
                maxSpeed: 60
            }

            // Centre: direction + power
            Item {
                width: 160
                height: gaugeContainer.gaugeSize

                Column {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -10
                    spacing: 14

                    // Direction
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 72
                        height: 72
                        radius: 14
                        color: AppTheme.colorCardBg
                        border.width: 2
                        border.color: root.d.isForwardDirection ? AppTheme.colorActn : AppTheme.colorSec

                        Text {
                            anchors.centerIn: parent
                            text: root.d.isForwardDirection ? "D" : "R"
                            color: parent.border.color
                            font.family: "Oswald"
                            font.pixelSize: 50
                            font.bold: true
                        }
                    }

                    // Power
                    Column {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 4

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "POWER"
                            color: AppTheme.colorNeut70
                            font.pixelSize: AppTheme.sizeExtraSmall
                            font.bold: true
                        }

                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 4
                            Text {
                                id: powerText
                                text: root.powerKw.toFixed(1)
                                color: root.powerKw < 0 ? AppTheme.colorPrm : AppTheme.colorNeut100
                                font.family: AppTheme.fontMono
                                font.pixelSize: AppTheme.sizeHeader
                                font.bold: true
                            }
                            Text {
                                text: "kW"
                                color: AppTheme.colorNeut70
                                font.pixelSize: AppTheme.sizeExtraSmall
                                font.bold: true
                                anchors.baseline: powerText.baseline
                            }
                        }

                        // Power bar (cyan when regen)
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 130
                            height: 8
                            radius: 4
                            color: AppTheme.colorNeut30

                            Rectangle {
                                height: parent.height
                                radius: parent.radius
                                width: parent.width * Math.min(Math.abs(root.powerKw) / root.maxPowerKw, 1)
                                color: root.powerKw < 0 ? AppTheme.colorPrm : AppTheme.colorActn
                                Behavior on width { NumberAnimation { duration: 150 } }
                            }
                        }
                    }
                }
            }

            RpmGauge {
                width: gaugeContainer.gaugeSize
                height: gaugeContainer.gaugeSize
                rpmValue: root.motorRpm
                maxRpm: 4000
                redlineRpm: 3500
            }
        }
    }

    // Separator
    Rectangle {
        id: separator
        height: 2
        color: AppTheme.colorActn
        opacity: 0.5
        anchors {
            left: root.left
            leftMargin: 30
            right: root.right
            rightMargin: 30
            bottom: bottomInfo.top
            bottomMargin: 5
        }
    }

    // Bottom info
    Row {
        id: bottomInfo
        anchors {
            left: root.left
            leftMargin: 30
            right: root.right
            rightMargin: 30
            bottom: root.bottom
            bottomMargin: 10
        }

        readonly property int blockWidth: 108
        spacing: (width - blockWidth * 6) / 5

        InfoBlock {
            width: bottomInfo.blockWidth
            labelText: "MOTOR"
            valueText: root.d.motorTemp.toFixed(0)
            valueUnit: "°C"
            valueColor: root.d.motorTemp > 85 ? AppTheme.colorSec : AppTheme.colorNeut100
        }

        InfoBlock {
            width: bottomInfo.blockWidth
            labelText: "MOSFET"
            valueText: root.d.mosfetTemp.toFixed(0)
            valueUnit: "°C"
            valueColor: root.d.mosfetTemp > 75 ? AppTheme.colorSec : AppTheme.colorNeut100
        }

        // Battery state of charge (from the BMS) with a small bar
        Column {
            width: bottomInfo.blockWidth
            spacing: 4

            readonly property int soc: root.d.bmsSocPercent
            readonly property color socColor: soc <= 10 ? AppTheme.colorAlert
                                            : soc <= 20 ? AppTheme.colorSec
                                            : AppTheme.colorNeut100

            InfoBlock {
                labelText: "BATTERY"
                valueText: root.d.isBmsOk ? parent.soc : "--"
                valueUnit: "%"
                valueColor: parent.socColor
            }
            Rectangle {
                width: 90
                height: 4
                radius: 2
                color: AppTheme.colorNeut30
                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    width: parent.width * Math.max(0, Math.min(parent.parent.soc / 100, 1))
                    color: parent.parent.soc <= 20 ? parent.parent.socColor : AppTheme.colorActn
                }
            }
        }

        InfoBlock {
            width: bottomInfo.blockWidth
            labelText: "BATT TEMP"
            valueText: root.battTempMax > -90 ? root.battTempMax.toFixed(0) : "--"
            valueUnit: "°C"
            valueColor: root.battTempMax > 45 ? AppTheme.colorSec : AppTheme.colorNeut100
        }

        // Throttle with a small bar
        Column {
            width: bottomInfo.blockWidth
            spacing: 4

            InfoBlock {
                labelText: "THROTTLE"
                valueText: root.d.throttlePercent
                valueUnit: "%"
            }
            Rectangle {
                width: 90
                height: 4
                radius: 2
                color: AppTheme.colorNeut30
                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    width: parent.width * Math.min(root.d.throttlePercent / 100, 1)
                    color: AppTheme.colorActn
                }
            }
        }

        InfoBlock {
            width: bottomInfo.blockWidth
            labelText: "BRAKE"
            valueText: root.d.isBrakePressed ? "ON" : "OFF"
            valueColor: root.d.isBrakePressed ? AppTheme.colorAlert : AppTheme.colorNeut100
        }
    }
}
