import QtQuick
import QtQuick.Layouts
import Dashboard

AppFrame {
    id: root
    title: "System"

    RowLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 28

        // Values
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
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

                ColumnLayout {
                    id: valueRow
                    required property var modelData
                    spacing: 0

                    RowLayout {
                        spacing: 8

                        Txt {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            verticalAlignment: Text.AlignVCenter
                            text: valueRow.modelData.label
                            color: AppTheme.dim
                            font.pixelSize: 18
                        }

                        Txt {
                            text: Kart.online ? valueRow.modelData.value : "--"
                            font.pixelSize: 22
                        }

                        Txt {
                            Layout.preferredWidth: 32
                            text: valueRow.modelData.unit
                            color: AppTheme.dim
                            font.family: AppTheme.fontMedium
                            font.pixelSize: 16
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: AppTheme.line
                    }
                }
            }
        }

        // Signals, CAN, faults
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            spacing: 10

            GridLayout {
                columns: 3
                columnSpacing: 2
                rowSpacing: 6

                Repeater {
                    model: [
                        {
                            label: "Key on",
                            isOn: Kart.d.isKeyOn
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
                            label: "Brake",
                            isOn: Kart.d.isBrakePressed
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
                            label: "Precharge",
                            isOn: Kart.d.isPrechargeOn
                        },
                        {
                            label: "Contactor",
                            isOn: Kart.d.isContactorOn
                        },
                        {
                            label: "Motor on",
                            isOn: Kart.d.isMotorEnabled
                        },
                        {
                            label: "BMS OK",
                            isOn: Kart.d.isBmsOk
                        }
                    ]

                    Slant {
                        required property var modelData
                        readonly property bool lit: Kart.online && modelData.isOn
                        Layout.fillWidth: true
                        Layout.preferredHeight: 34
                        lean: 9
                        color: lit ? (modelData.isBad ? AppTheme.alert : AppTheme.accent) : AppTheme.panel

                        Txt {
                            anchors.centerIn: parent
                            text: parent.modelData.label
                            color: parent.lit ? AppTheme.bg : AppTheme.faint
                        }
                    }
                }
            }

            RowLayout {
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

            Txt {
                text: "Faults"
                font.pixelSize: 20
            }

            // Takes all the space left
            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 8
                model: Kart.faults

                Txt {
                    visible: Kart.faults.length === 0
                    text: Kart.online ? "None" : "Waiting for the VCU"
                    color: AppTheme.dim
                    font.family: AppTheme.fontMedium
                    font.pixelSize: 18
                }

                delegate: RowLayout {
                    id: faultRow
                    required property var modelData
                    width: ListView.view.width
                    spacing: 11

                    Rectangle {
                        Layout.preferredWidth: 5
                        Layout.fillHeight: true
                        color: faultRow.modelData.isFault ? AppTheme.alert : AppTheme.warn
                    }

                    ColumnLayout {
                        spacing: 2

                        Txt {
                            text: faultRow.modelData.name
                            font.pixelSize: 18
                        }

                        Txt {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            text: Kart.faultHelp[faultRow.modelData.name] || ""
                            color: AppTheme.dim
                            font.family: AppTheme.fontMedium
                        }
                    }
                }
            }
        }
    }
}
