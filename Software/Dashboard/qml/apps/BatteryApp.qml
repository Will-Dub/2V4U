import QtQuick
import QtQuick.Layouts
import Dashboard

AppFrame {
    id: root
    title: "Battery"

    // Chart: the middle is the pack average, the top and bottom are +-spanV
    readonly property real devStartV: 0.015     // a bar starts to turn red
    readonly property real devFullV: 0.030      // fully red
    readonly property var cells: Kart.d.cellVoltages
    readonly property bool known: Kart.online && cells.length > 0
    readonly property real cellMin: known ? Math.min(...cells) : NaN
    readonly property real cellMax: known ? Math.max(...cells) : NaN
    readonly property real cellAvg: known ? cells.reduce((a, b) => a + b, 0) / cells.length : NaN
    readonly property real spanV: {
        const off = known ? Math.max(cellMax - cellAvg, cellAvg - cellMin) : 0;
        return off > 0.09 ? 0.2 : off > 0.045 ? 0.1 : 0.05;
    }

    readonly property var protectionNames: ["Cell high", "Cell low", "Pack high", "Pack low", "Charge hot", "Charge cold", "Discharge hot", "Discharge cold", "Charge current", "Discharge current", "Short circuit", "BMS chip", "Locked"]
    readonly property var protections: {
        const rows = [];
        for (let bit = 0; bit < protectionNames.length; bit++) {
            const active = ((Kart.d.bmsProtectionFlags >> bit) & 1) === 1;
            const count = Number(Kart.d.bmsProtectionCounts[bit]) || 0;
            if (active || count > 0)
                rows.push({
                    name: protectionNames[bit],
                    active: active,
                    count: count
                });
        }
        rows.sort((a, b) => b.active - a.active || b.count - a.count);
        return rows;
    }

    function ratio(v) {
        return Math.max(0, Math.min(1, 0.5 + (v - cellAvg) / (2 * spanV)));
    }

    function cellColor(v) {
        if (v >= 3.65 || v <= 2.8)
            return AppTheme.alert;
        const t = Math.max(0, Math.min(1, (Math.abs(v - cellAvg) - devStartV) / (devFullV - devStartV)));
        return Qt.tint(AppTheme.accent, Qt.alpha(AppTheme.alert, t));
    }

    // White line at a voltage, inside a CellBar
    component Mark: Rectangle {
        property real volts
        y: root.known && volts > 0 ? (parent.height - height) * (1 - root.ratio(volts)) : 0
        width: parent.width
        height: 3
        color: AppTheme.text
    }

    // One cell: its voltage, and the lowest and highest seen since the start
    component CellBar: Rectangle {
        id: bar
        property int cell
        readonly property real v: root.known ? root.cells[cell] : NaN
        readonly property real low: Number(Kart.d.cellLowestVoltages[cell])
        readonly property real high: Number(Kart.d.cellHighestVoltages[cell])
        readonly property bool hasRecord: root.known && low > 0 && low < 10 && high > 0 && high < 10

        Layout.fillWidth: true
        Layout.fillHeight: true
        color: AppTheme.panel

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: root.known ? parent.height * root.ratio(bar.v) : 0
            color: root.known ? root.cellColor(bar.v) : AppTheme.panelHi

            Behavior on height {
                NumberAnimation {
                    duration: 200
                }
            }
        }

        Mark {
            visible: bar.hasRecord
            volts: bar.low
        }

        Mark {
            visible: bar.hasRecord
            volts: bar.high
        }
    }

    // One temperature probe, with a mark at the limit
    component Probe: ColumnLayout {
        id: probe
        property string name
        property real temp
        readonly property real maxTemp: 70
        readonly property real limit: 55
        spacing: 3

        RowLayout {
            Txt {
                Layout.fillWidth: true
                text: probe.name
                color: AppTheme.dim
            }

            Txt {
                text: isNaN(probe.temp) ? "--" : probe.temp.toFixed(1) + "°"
                color: AppTheme.level(probe.temp, 45, probe.limit)
                font.pixelSize: 18
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 6
            color: AppTheme.panelHi

            Rectangle {
                width: isNaN(probe.temp) ? 0 : parent.width * Math.max(0, Math.min(1, probe.temp / probe.maxTemp))
                height: parent.height
                color: probe.temp >= probe.limit ? AppTheme.alert : probe.temp >= 45 ? AppTheme.warn : AppTheme.accent
            }

            Rectangle {
                x: parent.width * probe.limit / probe.maxTemp
                width: 2
                height: parent.height
                color: AppTheme.text
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 26

        // Left: charge
        ColumnLayout {
            Layout.alignment: Qt.AlignTop
            spacing: 18

            RowLayout {
                spacing: 4

                BigTxt {
                    Layout.alignment: Qt.AlignBaseline
                    text: root.known ? Kart.soc : "--"
                    font.pixelSize: 88
                }

                Txt {
                    Layout.alignment: Qt.AlignBaseline
                    text: "%"
                    color: AppTheme.dim
                    font.pixelSize: 28
                }
            }

            SegBar {
                Layout.preferredHeight: 18
                count: 12
                segmentWidth: 16
                value: Kart.soc / 100
                color: AppTheme.charge(Kart.soc)
            }

            Stat {
                live: true
                label: "Voltage"
                value: Kart.d.bmsVoltage.toFixed(1)
                unit: "V"
                size: 34
            }

            Stat {
                live: true
                label: "Current"
                value: Kart.d.bmsCurrent.toFixed(1)
                unit: "A"
                size: 34
            }

            RowLayout {
                spacing: 14

                Repeater {
                    model: ["Charge", "Discharge"]

                    Txt {
                        required property int index
                        required property string modelData
                        readonly property bool on: (Kart.d.bmsFetStatus >> index) & 1
                        visible: Kart.online
                        text: modelData + (on ? " on" : " off")
                        color: on ? AppTheme.dim : AppTheme.alert
                        font.pixelSize: 15
                    }
                }
            }
        }

        // Middle: cells
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 6

            RowLayout {
                Txt {
                    Layout.fillWidth: true
                    text: "Cells"
                    font.pixelSize: 18
                }

                Txt {
                    text: root.known ? "± " + (root.spanV * 1000).toFixed(0) + " mV around " + root.cellAvg.toFixed(3) + " V" : ""
                    color: AppTheme.dim
                    font.family: AppTheme.fontMedium
                    font.pixelSize: 15
                }
            }

            // Bars, with a line at the pack average
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                RowLayout {
                    anchors.fill: parent
                    spacing: 4
                    uniformCellSizes: true

                    Repeater {
                        model: 16

                        CellBar {
                            required property int index
                            cell: index
                        }
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 1
                    color: AppTheme.text
                    opacity: 0.5
                }
            }

            // Cell numbers
            RowLayout {
                spacing: 4
                uniformCellSizes: true

                Repeater {
                    model: 16

                    Txt {
                        required property int index
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: index + 1
                        color: root.known && Math.abs(root.cells[index] - root.cellAvg) > root.devFullV ? AppTheme.alert : AppTheme.dim
                        font.pixelSize: 14
                    }
                }
            }

            RowLayout {
                spacing: 26

                Stat {
                    label: "Lowest"
                    value: root.known ? root.cellMin.toFixed(3) : "--"
                    unit: "V"
                    size: 30
                }

                Stat {
                    label: "Highest"
                    value: root.known ? root.cellMax.toFixed(3) : "--"
                    unit: "V"
                    size: 30
                }

                Stat {
                    readonly property real delta: (root.cellMax - root.cellMin) * 1000
                    label: "Difference"
                    value: root.known ? delta.toFixed(0) : "--"
                    unit: "mV"
                    size: 30
                    color: AppTheme.level(delta, 50, 100)
                }
            }
        }

        // Right: temperatures and protections
        ColumnLayout {
            Layout.preferredWidth: 168
            Layout.maximumWidth: 168
            Layout.fillHeight: true
            spacing: 12

            Txt {
                text: "Temperature"
                font.pixelSize: 18
            }

            Repeater {
                model: Kart.d.packTemperatures

                Probe {
                    required property int index
                    required property var modelData
                    name: "Probe " + (index + 1)
                    temp: Number(modelData)
                }
            }

            Txt {
                Layout.topMargin: 8
                text: "Protections"
                font.pixelSize: 18
            }

            // Takes all the space left
            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 4
                model: root.protections

                Txt {
                    visible: root.protections.length === 0
                    text: "None since the start"
                    color: AppTheme.dim
                    font.family: AppTheme.fontMedium
                }

                delegate: RowLayout {
                    id: protection
                    required property var modelData
                    width: ListView.view.width

                    Txt {
                        Layout.fillWidth: true
                        text: protection.modelData.name
                        elide: Text.ElideRight
                        color: protection.modelData.active ? AppTheme.alert : AppTheme.dim
                    }

                    Txt {
                        text: protection.modelData.count
                    }
                }
            }
        }
    }

    // BMS lost
    Rectangle {
        anchors.fill: parent
        visible: Kart.online && !Kart.d.isBmsOk
        color: Qt.alpha(AppTheme.bg, 0.85)

        Column {
            anchors.centerIn: parent

            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "No answer from the BMS"
                color: AppTheme.alert
                font.family: AppTheme.fontBlack
                font.pixelSize: 36
            }

            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Check its cable"
                color: AppTheme.dim
                font.pixelSize: 20
            }
        }
    }
}
