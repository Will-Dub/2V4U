import QtQuick
import QtQuick.Layouts
import Dashboard

AppFrame {
    id: root
    title: "Trip"

    RowLayout {
        anchors.fill: parent
        spacing: 32

        TripCard {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 4
        }

        Rectangle {
            Layout.preferredWidth: 2
            Layout.fillHeight: true
            color: AppTheme.line
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: 3
            Layout.alignment: Qt.AlignTop
            spacing: 18

            Stat {
                label: "Average"
                value: Kart.tripSeconds > 1 ? (Kart.tripKm / Kart.tripSeconds * 3600).toFixed(1) : "--"
                unit: "km/h"
                size: 44
            }

            Stat {
                label: "Use"
                value: isNaN(Kart.whPerKm) ? "--" : Kart.whPerKm.toFixed(0)
                unit: "Wh/km"
                size: 44
            }

            Stat {
                label: "Odometer"
                value: Kart.odoKm.toFixed(1)
                unit: "km"
                size: 44
            }

            PushButton {
                Layout.preferredWidth: 200
                Layout.preferredHeight: 54
                text: "Reset trip"
                onClicked: Kart.resetTrip()
            }
        }
    }
}
