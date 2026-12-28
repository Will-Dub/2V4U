import QtQuick
import QtQuick.Layouts
import Dashboard

// Charge, temperatures and the apps button
Rectangle {
    id: root

    readonly property bool hasCharge: Kart.online && Kart.d.isBmsOk

    signal openApps

    color: AppTheme.panel

    component Temperature: RowLayout {
        id: temperature

        property string icon
        property real value
        property real warnAt
        property real alertAt

        spacing: 7

        Icon {
            name: temperature.icon
            color: AppTheme.dim
        }

        Txt {
            Layout.preferredWidth: 58       // same width for 9° and 100°
            text: isNaN(temperature.value) ? "--" : temperature.value.toFixed(0) + "°"
            color: AppTheme.level(temperature.value, temperature.warnAt, temperature.alertAt)
            font.pixelSize: 24
        }
    }

    // Swipe up opens the apps too
    MouseArea {
        anchors.fill: parent
        property real startY
        onPressed: event => startY = event.y
        onPositionChanged: event => {
            if (startY - event.y > 30)
                root.openApps();
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        spacing: 10

        // Charge
        Icon {
            name: "battery"
            size: 28
            color: AppTheme.dim
        }

        SegBar {
            Layout.preferredHeight: 20
            count: 12
            segmentWidth: 14
            value: root.hasCharge ? Kart.soc / 100 : 0
            color: AppTheme.charge(Kart.soc)
        }

        Txt {
            Layout.fillWidth: true
            text: root.hasCharge ? Kart.soc + "%" : "--"
            font.pixelSize: 24
        }

        // Temperatures
        RowLayout {
            spacing: 26

            Temperature {
                icon: "motor"
                value: Kart.d.motorTemp
                warnAt: 85
                alertAt: 100
            }

            Temperature {
                icon: "chip"
                value: Kart.d.mosfetTemp
                warnAt: 75
                alertAt: 85
            }

            Temperature {
                icon: "battery"
                value: Kart.packTemp
                warnAt: 45
                alertAt: 55
            }
        }

        // Apps button
        Item {
            Layout.preferredWidth: 104
            Layout.fillHeight: true
            clip: true

            Slant {
                anchors.fill: parent
                anchors.rightMargin: -20    // hides the slanted side
                color: appsArea.pressed ? AppTheme.accent : AppTheme.panelHi
            }

            Icon {
                anchors.centerIn: parent
                name: "apps"
                size: 28
            }

            MouseArea {
                id: appsArea
                anchors.fill: parent
                onClicked: root.openApps()
            }
        }
    }
}
