import QtQuick
import QtQuick.Layouts
import Dashboard

// Top strip, on the driving screen
RowLayout {
    id: root
    signal openFaults

    readonly property color tone: Kart.state === "OFFLINE" || Kart.state === "FAULT" ? AppTheme.alert : Kart.state === "DRIVE" ? AppTheme.accent : AppTheme.text

    spacing: 16

    Slant {
        Layout.preferredWidth: stateText.implicitWidth + 60
        Layout.preferredHeight: 36
        Layout.leftMargin: -14          // hides the slanted side
        Layout.alignment: Qt.AlignTop
        color: root.tone

        Txt {
            id: stateText
            anchors.centerIn: parent
            text: Kart.state
            color: AppTheme.bg
            font.family: AppTheme.fontBlack
            font.pixelSize: 20
        }
    }

    Txt {
        Layout.fillWidth: true
        text: Kart.stateHint
        elide: Text.ElideRight
        color: AppTheme.dim
        font.family: AppTheme.fontMedium
        font.pixelSize: 18
    }

    // Worst fault, tap to see them all
    Slant {
        visible: Kart.faults.length > 0
        Layout.preferredWidth: faultRow.implicitWidth + 36
        Layout.preferredHeight: 28
        color: Kart.hasFault ? AppTheme.alert : AppTheme.warn

        RowLayout {
            id: faultRow
            anchors.centerIn: parent
            spacing: 6

            Icon {
                name: "warning"
                size: 18
                color: AppTheme.bg
            }

            Txt {
                text: Kart.worst ? Kart.worst.name + (Kart.faults.length > 1 ? "  +" + (Kart.faults.length - 1) : "") : ""
                color: AppTheme.bg
            }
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
    }

    Txt {
        text: {
            const s = Math.floor(Kart.d.tickMs / 1000);
            const two = n => String(n).padStart(2, "0");
            return (s >= 3600 ? Math.floor(s / 3600) + ":" : "") + two(Math.floor(s % 3600 / 60)) + ":" + two(s % 60);
        }
        color: AppTheme.dim
        font.pixelSize: 18
    }

    Icon {
        Layout.rightMargin: 18
        name: "link"
        size: 22
        color: UsbDashReceiver.isConnected ? AppTheme.text : AppTheme.faint
    }
}
