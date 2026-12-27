import QtQuick
import Dashboard

Item {
    Txt {
        x: 0
        y: 14
        text: "Range left"
        color: AppTheme.dim
        font.pixelSize: 16
    }

    Row {
        x: 0
        y: 12
        spacing: 8

        Txt {
            id: range
            text: isNaN(Kart.rangeKm) ? "--" : Kart.rangeKm.toFixed(0)
            font.family: AppTheme.fontBlack
            font.pixelSize: 92
        }

        Txt {
            text: "km"
            color: AppTheme.dim
            font.pixelSize: 26
            anchors.baseline: range.baseline
        }
    }

    Txt {
        x: 0
        y: 130
        text: isNaN(Kart.rangeKm) ? "Drive 200 m to get an estimate" : "At " + Kart.whPerKm.toFixed(0) + " Wh/km, like this trip"
        color: AppTheme.dim
        font.family: AppTheme.fontMedium
        font.pixelSize: 16
    }

    Rectangle {
        x: 0
        y: 172
        width: 376
        height: 2
        color: AppTheme.line
    }

    Grid {
        x: 0
        y: 186
        columns: 3
        columnSpacing: 0
        rowSpacing: 12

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

            Item {
                required property var modelData
                width: 128
                height: 62

                Stat {
                    label: parent.modelData.label
                    value: parent.modelData.value
                    unit: parent.modelData.unit
                    size: 32
                }
            }
        }
    }
}
