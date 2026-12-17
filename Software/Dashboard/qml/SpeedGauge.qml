import QtQuick
import QtQuick.Shapes
import Dashboard

// Classic needle speedometer: bezel, printed scale, tapered needle, small digital readout.
Item {
    id: root

    width: 300
    height: 300

    required property real speedValue
    property real maxSpeed: 60
    property real majorStep: 10      // numbered ticks
    property real minorStep: 2       // small ticks
    property real warnFrom: 50       // amber band on the scale from here

    // 0 = 3 o'clock, clockwise. 135 -> starts bottom-left, 270 sweep -> ends bottom-right
    readonly property real startAngle: 135
    readonly property real sweepAngle: 270

    readonly property real cx: width / 2
    readonly property real cy: height / 2
    readonly property real radius: Math.min(width, height) / 2 - 4
    readonly property real tickOuter: radius - 14   // ticks hang inward from here

    function angleFor(v) {
        return startAngle + Math.max(0, Math.min(v / maxSpeed, 1)) * sweepAngle
    }

    // Needle position, with a little mechanical spring
    property real needleAngle: angleFor(speedValue)
    Behavior on needleAngle {
        SpringAnimation { spring: 4; damping: 0.35; epsilon: 0.05 }
    }

    // Bezel: open at the bottom like the scale, so it sits on the bottom row
    Shape {
        anchors.fill: parent
        ShapePath {
            fillColor: "transparent"
            strokeColor: AppTheme.colorNeut30
            strokeWidth: 6
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.cx; centerY: root.cy
                radiusX: root.radius - 3; radiusY: root.radius - 3
                startAngle: root.startAngle; sweepAngle: root.sweepAngle
            }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: AppTheme.colorNeut20
            strokeWidth: 1
            PathAngleArc {
                centerX: root.cx; centerY: root.cy
                radiusX: root.radius - 10; radiusY: root.radius - 10
                startAngle: root.startAngle; sweepAngle: root.sweepAngle
            }
        }
    }

    // Warning band (outer edge of the scale)
    Shape {
        anchors.fill: parent
        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.alpha(AppTheme.colorSec, 0.55)
            strokeWidth: 5
            capStyle: ShapePath.FlatCap
            PathAngleArc {
                centerX: root.cx; centerY: root.cy
                radiusX: root.tickOuter - 3; radiusY: root.tickOuter - 3
                startAngle: root.angleFor(root.warnFrom)
                sweepAngle: root.angleFor(root.maxSpeed) - root.angleFor(root.warnFrom)
            }
        }
    }

    // Swept trail behind the needle (thin, under the ticks)
    Shape {
        anchors.fill: parent
        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.alpha(AppTheme.colorActn, 0.22)
            strokeWidth: 10
            capStyle: ShapePath.FlatCap
            PathAngleArc {
                centerX: root.cx; centerY: root.cy
                radiusX: root.tickOuter - 7; radiusY: root.tickOuter - 7
                startAngle: root.startAngle
                sweepAngle: root.needleAngle - root.startAngle
            }
        }
    }

    // Ticks
    Repeater {
        model: Math.round(root.maxSpeed / root.minorStep) + 1

        Item {
            readonly property real value: index * root.minorStep
            readonly property bool isMajor: Math.abs(value % root.majorStep) < 0.001
            readonly property bool isMid: !isMajor && Math.abs(value % (root.majorStep / 2)) < 0.001

            width: root.width
            height: root.height
            rotation: root.angleFor(value)

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: root.width / 2 - root.tickOuter
                anchors.verticalCenter: parent.verticalCenter
                width: parent.isMajor ? 18 : (parent.isMid ? 12 : 7)
                height: parent.isMajor ? 4 : 2
                antialiasing: true
                color: parent.value >= root.warnFrom
                       ? AppTheme.colorSec
                       : (parent.isMajor ? AppTheme.colorNeut100 : AppTheme.colorNeut60)
            }
        }
    }

    // Numerals
    Repeater {
        model: Math.round(root.maxSpeed / root.majorStep) + 1

        Item {
            width: root.width
            height: root.height
            rotation: root.angleFor(index * root.majorStep)

            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: root.tickOuter - 38
                rotation: -parent.rotation
                text: index * root.majorStep
                color: index * root.majorStep >= root.warnFrom ? AppTheme.colorSec : AppTheme.colorNeut90
                font.family: "Oswald"
                font.pixelSize: Math.round(root.radius * 0.15)
                font.bold: true
            }
        }
    }

    // Digital readout + unit (lower half, under the hub)
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.cy + root.radius * 0.30
        spacing: -4

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Math.round(root.speedValue)
            color: AppTheme.colorNeut100
            font.family: "Oswald"
            font.pixelSize: Math.round(root.radius * 0.26)
            font.bold: true
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "km/h"
            color: AppTheme.colorNeut60
            font.family: AppTheme.fontMono
            font.pixelSize: AppTheme.sizeExtraSmall
        }
    }

    // Needle
    Item {
        width: root.width
        height: root.height
        rotation: root.needleAngle

        Shape {
            anchors.fill: parent
            antialiasing: true
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: AppTheme.colorActn
                strokeColor: "transparent"
                // Tapered: wide at the hub, sharp at the tip, short tail behind
                startX: root.cx - 18; startY: root.cy - 2
                PathLine { x: root.cx;                    y: root.cy - 5 }
                PathLine { x: root.cx + root.tickOuter - 6; y: root.cy - 1 }
                PathLine { x: root.cx + root.tickOuter - 6; y: root.cy + 1 }
                PathLine { x: root.cx;                    y: root.cy + 5 }
                PathLine { x: root.cx - 18;               y: root.cy + 2 }
            }
        }
    }

    // Hub
    Rectangle {
        anchors.centerIn: parent
        width: 22; height: 22; radius: 11
        color: AppTheme.colorNeut20
        border.color: AppTheme.colorNeut50
        border.width: 2
    }
    Rectangle {
        anchors.centerIn: parent
        width: 6; height: 6; radius: 3
        color: AppTheme.colorActn
    }
}
