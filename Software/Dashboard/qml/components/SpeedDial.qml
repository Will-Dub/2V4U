import QtQuick
import Dashboard

// Big speed dial with the direction (R / D) in its gap
ArcGauge {
    id: root

    // 0..1 during the start animation, -1 the rest of the time
    property real sweep: -1

    from: 0
    to: Kart.maxSpeed
    major: 10
    minors: 5
    labelSize: 22
    thickness: 14
    value: {
        if (sweep >= 0)
            return sweep * Kart.maxSpeed;
        return Kart.online ? Kart.speed : 0;
    }

    component Direction: Slant {
        id: direction

        property string letter
        property bool active: false
        property color activeColor: AppTheme.accent

        width: 66
        height: 48
        color: active ? activeColor : AppTheme.panel

        Txt {
            anchors.centerIn: parent
            text: direction.letter
            color: direction.active ? AppTheme.bg : AppTheme.faint
            font.family: AppTheme.fontBlack
            font.pixelSize: 32
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: -8

        BigTxt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Kart.online ? Math.round(Kart.speed) : "--"
            font.pixelSize: 150
            font.letterSpacing: -7
        }

        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "km/h"
            color: AppTheme.dim
            font.pixelSize: 22
        }
    }

    Row {
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: 22
        }
        spacing: 4

        Direction {
            letter: "R"
            active: Kart.online && !Kart.d.isForwardDirection
            activeColor: AppTheme.text
        }

        Direction {
            letter: "D"
            active: Kart.online && Kart.d.isForwardDirection
        }
    }
}
