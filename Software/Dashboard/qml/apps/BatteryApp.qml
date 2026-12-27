import QtQuick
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

    // Left
    Column {
        x: 22
        y: 14
        width: 180
        spacing: 8

        Row {
            spacing: 4

            Txt {
                id: socText
                text: root.known ? Kart.soc : "--"
                font.family: AppTheme.fontBlack
                font.pixelSize: 88
            }

            Txt {
                text: "%"
                color: AppTheme.dim
                font.pixelSize: 28
                anchors.baseline: socText.baseline
            }
        }

        SegBar {
            height: 18
            count: 12
            segmentWidth: 16
            value: Kart.soc / 100
            color: AppTheme.charge(Kart.soc)
        }

        Item {
            width: 1
            height: 6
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

        Row {
            spacing: 14

            Repeater {
                model: ["Charge", "Discharge"]

                Txt {
                    required property int index
                    required property string modelData
                    visible: Kart.online
                    readonly property bool on: (Kart.d.bmsFetStatus >> index) & 1
                    text: modelData + (on ? " on" : " off")
                    color: on ? AppTheme.dim : AppTheme.alert
                    font.pixelSize: 15
                }
            }
        }
    }

    // Cells
    Item {
        x: 224
        y: 14
        width: 360
        height: 396

        Txt {
            text: "Cells"
            font.pixelSize: 18
        }

        Txt {
            anchors.right: parent.right
            text: root.known ? "± " + (root.spanV * 1000).toFixed(0) + " mV around " + root.cellAvg.toFixed(3) + " V" : ""
            color: AppTheme.dim
            font.family: AppTheme.fontMedium
            font.pixelSize: 15
        }

        Item {
            id: chart
            y: 32
            width: parent.width
            height: 262

            Repeater {
                model: 16

                Item {
                    id: bar
                    required property int index
                    readonly property real v: root.known ? root.cells[index] : NaN
                    readonly property real low: Number(Kart.d.cellLowestVoltages[index])
                    readonly property real high: Number(Kart.d.cellHighestVoltages[index])
                    readonly property bool hasRecord: root.known && low > 0 && low < 10 && high > 0 && high < 10
                    x: index * 22.5
                    width: 18
                    height: parent.height

                    Rectangle {
                        width: parent.width
                        height: 238
                        color: AppTheme.panel
                    }

                    Rectangle {
                        width: parent.width
                        height: root.known ? 238 * root.ratio(bar.v) : 0
                        y: 238 - height
                        color: root.known ? root.cellColor(bar.v) : AppTheme.panelHi

                        Behavior on height {
                            NumberAnimation {
                                duration: 200
                            }
                        }
                    }

                    // Lowest and highest seen since the start
                    Rectangle {
                        visible: bar.hasRecord
                        width: parent.width
                        height: 3
                        y: bar.hasRecord ? 238 * (1 - root.ratio(bar.high)) - 1 : 0
                        color: AppTheme.text
                    }

                    Rectangle {
                        visible: bar.hasRecord
                        width: parent.width
                        height: 3
                        y: bar.hasRecord ? Math.min(235, 238 * (1 - root.ratio(bar.low)) - 1) : 0
                        color: AppTheme.text
                    }

                    Txt {
                        y: 240
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: bar.index + 1
                        color: root.known && Math.abs(bar.v - root.cellAvg) > root.devFullV ? AppTheme.alert : AppTheme.dim
                        font.pixelSize: 14
                    }
                }
            }

            Rectangle {
                y: 118
                width: 356
                height: 1
                color: AppTheme.text
                opacity: 0.5
            }
        }

        Row {
            y: 318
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

    // Right
    Column {
        x: 612
        y: 14
        width: 168
        spacing: 12

        Txt {
            text: "Temperature"
            font.pixelSize: 18
        }

        Repeater {
            model: Kart.d.packTemperatures

            Column {
                required property int index
                required property var modelData
                readonly property real t: Number(modelData)
                spacing: 3

                Row {
                    Txt {
                        width: 104
                        text: "Probe " + (parent.parent.index + 1)
                        color: AppTheme.dim
                        font.pixelSize: 16
                    }

                    Txt {
                        width: 64
                        horizontalAlignment: Text.AlignRight
                        text: isNaN(parent.parent.t) ? "--" : parent.parent.t.toFixed(1) + "°"
                        color: AppTheme.level(parent.parent.t, 45, 55)
                        font.pixelSize: 18
                    }
                }

                Rectangle {
                    width: 168
                    height: 6
                    color: AppTheme.panelHi

                    Rectangle {
                        height: 6
                        width: isNaN(parent.parent.t) ? 0 : 168 * Math.max(0, Math.min(1, parent.parent.t / 70))
                        color: parent.parent.t >= 55 ? AppTheme.alert : parent.parent.t >= 45 ? AppTheme.warn : AppTheme.accent
                    }

                    Rectangle {
                        x: 168 * 55 / 70
                        width: 2
                        height: 6
                        color: AppTheme.text
                    }
                }
            }
        }

        Item {
            width: 1
            height: 2
        }

        Txt {
            text: "Protections"
            font.pixelSize: 18
        }

        Txt {
            visible: root.protections.length === 0
            text: "None since the start"
            color: AppTheme.dim
            font.family: AppTheme.fontMedium
            font.pixelSize: 16
        }

        Flickable {
            width: 168
            height: 160
            contentHeight: protectionList.height
            clip: true

            Column {
                id: protectionList
                spacing: 4

                Repeater {
                    model: root.protections

                    Row {
                        required property var modelData

                        Txt {
                            width: 136
                            text: parent.modelData.name
                            elide: Text.ElideRight
                            color: parent.modelData.active ? AppTheme.alert : AppTheme.dim
                            font.pixelSize: 16
                        }

                        Txt {
                            width: 32
                            horizontalAlignment: Text.AlignRight
                            text: parent.modelData.count
                            font.pixelSize: 16
                        }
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
