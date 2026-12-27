import QtQuick
import Dashboard

// Top strip, on the driving screen
Item {
    id: root
    signal openFaults
    width: 800
    height: 44

    readonly property color tone: Kart.state === "OFFLINE" || Kart.state === "FAULT" ? AppTheme.alert : Kart.state === "DRIVE" ? AppTheme.accent : AppTheme.text

    Slant {
        x: -14
        width: stateText.implicitWidth + 60
        height: 36
        color: root.tone

        Txt {
            id: stateText
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: 5
            text: Kart.state
            color: AppTheme.bg
            font.family: AppTheme.fontBlack
            font.pixelSize: 20
        }
    }

    Txt {
        x: stateText.implicitWidth + 62
        y: 7
        text: Kart.stateHint
        color: AppTheme.dim
        font.family: AppTheme.fontMedium
        font.pixelSize: 18
    }

    Row {
        anchors {
            right: parent.right
            rightMargin: 18
            top: parent.top
            topMargin: 6
        }
        spacing: 16

        Slant {
            visible: Kart.faults.length > 0
            width: faultText.implicitWidth + 58
            height: 28
            color: Kart.hasFault ? AppTheme.alert : AppTheme.warn

            Icon {
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                name: "warning"
                size: 18
                color: AppTheme.bg
            }

            Txt {
                id: faultText
                x: 38
                anchors.verticalCenter: parent.verticalCenter
                text: Kart.worst ? Kart.worst.name + (Kart.faults.length > 1 ? "  +" + (Kart.faults.length - 1) : "") : ""
                color: AppTheme.bg
                font.pixelSize: 16
            }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -8
                onClicked: root.openFaults()
            }
        }

        Txt {
            visible: Kart.demo
            text: "DEMO"
            color: AppTheme.warn
            font.pixelSize: 18
            anchors.verticalCenter: parent.verticalCenter
        }

        Txt {
            text: {
                const s = Math.floor(Kart.d.tickMs / 1000);
                const two = n => String(n).padStart(2, "0");
                return (s >= 3600 ? Math.floor(s / 3600) + ":" : "") + two(Math.floor(s % 3600 / 60)) + ":" + two(s % 60);
            }
            color: AppTheme.dim
            font.pixelSize: 18
            anchors.verticalCenter: parent.verticalCenter
        }

        Icon {
            name: "link"
            size: 22
            color: UsbDashReceiver.isConnected ? AppTheme.text : AppTheme.faint
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
