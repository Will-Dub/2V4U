import QtQuick
import Dashboard

AppFrame {
    id: root
    title: "Trip"

    TripCard {
        x: 22
        y: 4
    }

    Rectangle {
        x: 440
        y: 20
        width: 2
        height: 380
        color: AppTheme.line
    }

    Column {
        x: 474
        y: 18
        spacing: 22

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
            width: 200
            height: 54
            text: "Reset trip"
            onClicked: Kart.resetTrip()
        }
    }
}
