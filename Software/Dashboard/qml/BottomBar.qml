import QtQuick
import Dashboard

// Charge, temperatures and the apps button
Rectangle {
    id: root

    readonly property bool hasCharge: Kart.online && Kart.d.isBmsOk

    signal openApps

    height: 48
    color: AppTheme.panel

    component Temperature: Row {
        id: temperature

        property string icon
        property real value
        property real warnAt
        property real alertAt

        spacing: 7

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: temperature.icon
            color: AppTheme.dim
        }

        Txt {
            width: 58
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
                root.openApps()
        }
    }

    // Charge
    Row {
        x: 18
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "battery"
            size: 28
            color: AppTheme.dim
        }

        SegBar {
            anchors.verticalCenter: parent.verticalCenter
            height: 20
            count: 12
            segmentWidth: 14
            value: root.hasCharge ? Kart.soc / 100 : 0
            color: AppTheme.charge(Kart.soc)
        }

        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: root.hasCharge ? Kart.soc + "%" : "--"
            font.pixelSize: 24
        }
    }

    // Temperatures
    Row {
        x: 372
        anchors.verticalCenter: parent.verticalCenter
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
        anchors.right: parent.right
        width: 104
        height: parent.height
        clip: true

        Slant {
            x: 6
            width: 116
            height: parent.height
            color: appsArea.pressed ? AppTheme.accent : AppTheme.panelHi
        }

        Icon {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: 6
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
