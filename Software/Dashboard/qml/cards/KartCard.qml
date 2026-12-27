import QtQuick
import Dashboard

Item {
    id: root

    component Callout: Item {
        id: callout
        property string label
        property string value
        property string unit
        property color color: AppTheme.text
        width: 90
        height: 56

        Stat {
            live: true
            label: callout.label
            value: callout.value
            unit: callout.unit
            color: callout.color
            size: 28
        }
    }

    Callout {
        x: 0
        y: 128
        label: "Battery"
        value: isNaN(Kart.packTemp) ? "--" : Kart.packTemp.toFixed(0)
        unit: "°C"
        color: AppTheme.level(Kart.packTemp, 45, 55)
    }

    Callout {
        x: 298
        y: 128
        label: "Motor"
        value: Kart.d.motorTemp.toFixed(0)
        unit: "°C"
        color: AppTheme.level(Kart.d.motorTemp, 85, 100)
    }

    Callout {
        x: 298
        y: 34
        label: "Controller"
        value: Kart.d.mosfetTemp.toFixed(0)
        unit: "°C"
        color: AppTheme.level(Kart.d.mosfetTemp, 75, 85)
    }

    Callout {
        x: 0
        y: 34
        label: "Pack"
        value: Kart.d.bmsVoltage.toFixed(1)
        unit: "V"
    }

    Callout {
        x: 0
        y: 222
        label: "Contactor"
        value: Kart.d.isContactorOn ? "Closed" : "Open"
        color: Kart.d.isContactorOn ? AppTheme.accent : AppTheme.dim
    }

    Callout {
        x: 298
        y: 222
        label: "Cells"
        value: {
            const cells = Kart.d.cellVoltages;
            return cells.length ? ((Math.max(...cells) - Math.min(...cells)) * 1000).toFixed(0) : "--";
        }
        unit: "mV"
    }

    KartView {
        x: 98
        y: 26
    }
}
