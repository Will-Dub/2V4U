import QtQuick
import Dashboard

AppFrame {
    id: root
    title: "System"

    // Values
    Column {
        x: 22
        y: 14
        spacing: 0

        Repeater {
            model: [
                {
                    label: "Motor current",
                    value: Kart.d.motorCurrent.toFixed(1),
                    unit: "A"
                },
                {
                    label: "Asked current",
                    value: Kart.d.targetAmp.toFixed(1),
                    unit: "A"
                },
                {
                    label: "Battery current",
                    value: Kart.d.inputCurrent.toFixed(1),
                    unit: "A"
                },
                {
                    label: "Controller voltage",
                    value: Kart.d.inputVoltage.toFixed(1),
                    unit: "V"
                },
                {
                    label: "Motor",
                    value: Kart.d.motorTemp.toFixed(1),
                    unit: "°C"
                },
                {
                    label: "Controller",
                    value: Kart.d.mosfetTemp.toFixed(1),
                    unit: "°C"
                },
                {
                    label: "Motor speed",
                    value: Kart.motorRpm.toFixed(0),
                    unit: "rpm"
                },
                {
                    label: "Throttle",
                    value: Kart.d.throttlePercent,
                    unit: "%"
                },
                {
                    label: "IMU  x  y  z",
                    value: Kart.d.accelX.toFixed(2) + "  " + Kart.d.accelY.toFixed(2) + "  " + Kart.d.accelZ.toFixed(2),
                    unit: "g"
                }
            ]

            Item {
                required property var modelData
                width: 372
                height: 43

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: parent.modelData.label
                    color: AppTheme.dim
                    font.pixelSize: 18
                }

                Txt {
                    anchors {
                        right: parent.right
                        rightMargin: 44
                        verticalCenter: parent.verticalCenter
                    }
                    text: Kart.online ? parent.modelData.value : "--"
                    font.pixelSize: 22
                }

                Txt {
                    x: 336
                    anchors.verticalCenter: parent.verticalCenter
                    text: parent.modelData.unit
                    color: AppTheme.dim
                    font.family: AppTheme.fontMedium
                    font.pixelSize: 16
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: AppTheme.line
                }
            }
        }
    }

    // Signals
    Grid {
        x: 426
        y: 18
        columns: 3
        columnSpacing: 2
        rowSpacing: 8

        Repeater {
            model: [
                {
                    label: "Brake",
                    isOn: Kart.d.isBrakePressed
                },
                {
                    label: "Start",
                    isOn: Kart.d.isStartPressed
                },
                {
                    label: "E-stop",
                    isOn: Kart.d.isEStopPressed,
                    isBad: true
                },
                {
                    label: "Forward",
                    isOn: Kart.d.isForwardDirection
                },
                {
                    label: "Throttle OK",
                    isOn: Kart.d.isThrottleValid
                },
                {
                    label: "Motor on",
                    isOn: Kart.d.isMotorEnabled
                },
                {
                    label: "Precharge",
                    isOn: Kart.d.isPrechargeOn
                },
                {
                    label: "Contactor",
                    isOn: Kart.d.isContactorOn
                },
                {
                    label: "BMS OK",
                    isOn: Kart.d.isBmsOk
                }
            ]

            Slant {
                required property var modelData
                readonly property bool lit: Kart.online && modelData.isOn
                width: 118
                height: 38
                lean: 9
                color: lit ? (modelData.isBad ? AppTheme.alert : AppTheme.accent) : AppTheme.panel

                Txt {
                    anchors.centerIn: parent
                    text: parent.modelData.label
                    color: parent.lit ? AppTheme.bg : AppTheme.faint
                    font.pixelSize: 16
                }
            }
        }
    }

    Row {
        x: 434
        y: 166
        spacing: 30

        Stat {
            live: true
            label: "CAN received"
            value: Kart.d.canRxCount
            size: 24
        }

        Stat {
            live: true
            label: "Sent"
            value: Kart.d.canTxCount
            size: 24
        }

        Stat {
            live: true
            label: "Failed"
            value: Kart.d.canTxFailCount
            size: 24
            color: Kart.d.canTxFailCount > 0 ? AppTheme.warn : AppTheme.text
        }
    }

    // Faults
    Txt {
        x: 434
        y: 230
        text: "Faults"
        font.pixelSize: 20
    }

    Txt {
        visible: Kart.faults.length === 0
        x: 434
        y: 260
        text: Kart.online ? "None" : "Waiting for the VCU"
        color: AppTheme.dim
        font.family: AppTheme.fontMedium
        font.pixelSize: 18
    }

    ListView {
        x: 434
        y: 262
        width: 348
        height: 154
        clip: true
        spacing: 8
        model: Kart.faults
        delegate: Item {
            id: row
            required property var modelData
            width: ListView.view.width
            height: help.y + help.height

            Rectangle {
                width: 5
                height: parent.height
                color: row.modelData.isFault ? AppTheme.alert : AppTheme.warn
            }

            Txt {
                x: 16
                text: row.modelData.name
                font.pixelSize: 18
            }

            Txt {
                id: help
                x: 16
                y: 24
                width: parent.width - 16
                wrapMode: Text.WordWrap
                text: Kart.faultHelp[row.modelData.name] || ""
                color: AppTheme.dim
                font.family: AppTheme.fontMedium
                font.pixelSize: 16
            }
        }
    }
}
