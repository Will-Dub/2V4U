import QtQuick
import QtQuick.Layouts
import Dashboard

ColumnLayout {
    spacing: 12

    Txt {
        text: "Range left"
        color: AppTheme.dim
    }

    RowLayout {
        spacing: 8

        BigTxt {
            Layout.alignment: Qt.AlignBaseline
            text: isNaN(Kart.rangeKm) ? "--" : Kart.rangeKm.toFixed(0)
            font.pixelSize: 92
        }

        Txt {
            Layout.alignment: Qt.AlignBaseline
            text: "km"
            color: AppTheme.dim
            font.pixelSize: 26
        }
    }

    Txt {
        text: isNaN(Kart.rangeKm) ? "Drive 200 m to get an estimate" : "At " + Kart.whPerKm.toFixed(0) + " Wh/km, like this trip"
        color: AppTheme.dim
        font.family: AppTheme.fontMedium
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 2
        color: AppTheme.line
    }

    GridLayout {
        columns: 3
        rowSpacing: 12
        uniformCellWidths: true

        Repeater {
            model: [
                {
                    label: "Distance",
                    value: Kart.tripKm.toFixed(2),
                    unit: "km"
                },
                {
                    label: "Top speed",
                    value: Kart.topSpeed.toFixed(0),
                    unit: "km/h"
                },
                {
                    label: "Moving",
                    value: Math.floor(Kart.tripSeconds / 60) + ":" + String(Math.floor(Kart.tripSeconds % 60)).padStart(2, "0"),
                    unit: ""
                },
                {
                    label: "Used",
                    value: Kart.tripWh.toFixed(0),
                    unit: "Wh"
                },
                {
                    label: "Regen",
                    value: Kart.regenWh.toFixed(0),
                    unit: "Wh"
                },
                {
                    label: "Peak",
                    value: Kart.peakKw.toFixed(1),
                    unit: "kW"
                }
            ]

            Stat {
                required property var modelData
                Layout.fillWidth: true
                label: modelData.label
                value: modelData.value
                unit: modelData.unit
                size: 32
            }
        }
    }

    // Keeps everything at the top
    Item {
        Layout.fillHeight: true
    }
}
