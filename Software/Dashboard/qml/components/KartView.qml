import QtQuick
import Dashboard

// The kart seen from above. The battery fills up and the motor lights up.
// The positions here are the ones of the drawing, kart.svg.
Image {
    id: root

    readonly property real load: Math.min(1, Math.abs(Kart.d.motorCurrent) / 100)
    readonly property color motorColor: {
        const level = AppTheme.level(Kart.d.motorTemp, 85, 100);
        if (level !== AppTheme.text)
            return level;
        return Qt.tint(AppTheme.panelHi, Qt.alpha(AppTheme.accent, 0.15 + 0.85 * load));
    }

    source: "qrc:/assets/kart.svg"
    sourceSize: Qt.size(380, 580)       // drawn at 2x to stay sharp
    width: 190
    height: 290

    // Battery
    Rectangle {
        x: 32
        y: 130
        width: 34
        height: 76
        radius: 3
        color: AppTheme.bg
        border.color: AppTheme.text
        border.width: 1.5

        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                margins: 4
            }
            height: (parent.height - 8) * Math.max(0, Math.min(1, Kart.soc / 100))
            color: AppTheme.charge(Kart.soc)
        }
    }

    // Motor
    Rectangle {
        x: 124
        y: 164
        width: 40
        height: 40
        radius: 20
        color: root.motorColor
        border.color: AppTheme.text
        border.width: 1.5

        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }

        Rectangle {
            anchors.centerIn: parent
            width: 10
            height: 10
            radius: 5
            color: AppTheme.bg
        }
    }

    // Brake light
    Rectangle {
        x: 60
        y: 268
        width: 70
        height: 6
        color: Kart.d.isBrakePressed ? AppTheme.alert : AppTheme.panelHi
    }
}
