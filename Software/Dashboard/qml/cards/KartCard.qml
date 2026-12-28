import QtQuick
import QtQuick.Layouts
import Dashboard

RowLayout {
    id: root
    spacing: 8

    component Side: ColumnLayout {
        Layout.fillWidth: true
        Layout.preferredWidth: 1        // both sides get the same width
        spacing: 38
    }

    Side {
        Stat {
            live: true
            label: "Pack"
            value: Kart.d.bmsVoltage.toFixed(1)
            unit: "V"
        }

        Stat {
            live: true
            label: "Battery"
            value: isNaN(Kart.packTemp) ? "--" : Kart.packTemp.toFixed(0)
            unit: "°C"
            color: AppTheme.level(Kart.packTemp, 45, 55)
        }

        Stat {
            live: true
            label: "Contactor"
            value: Kart.d.isContactorOn ? "Closed" : "Open"
            color: Kart.d.isContactorOn ? AppTheme.accent : AppTheme.dim
        }
    }

    KartView {
        Layout.preferredWidth: 190
        Layout.preferredHeight: 290
    }

    Side {
        Stat {
            live: true
            label: "Controller"
            value: Kart.d.mosfetTemp.toFixed(0)
            unit: "°C"
            color: AppTheme.level(Kart.d.mosfetTemp, 75, 85)
        }

        Stat {
            live: true
            label: "Motor"
            value: Kart.d.motorTemp.toFixed(0)
            unit: "°C"
            color: AppTheme.level(Kart.d.motorTemp, 85, 100)
        }

        Stat {
            live: true
            label: "Cells"
            value: {
                const cells = Kart.d.cellVoltages;
                return cells.length ? ((Math.max(...cells) - Math.min(...cells)) * 1000).toFixed(0) : "--";
            }
            unit: "mV"
        }
    }
}
