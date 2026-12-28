import QtQuick
import QtQuick.Shapes
import Dashboard

// Dial with ticks, numbers and a filled sweep. Must be square. Angles: 0 = right, clockwise.
Item {
    id: root
    property real value: 0
    property real from: 0
    property real to: 60
    property real origin: from          // where the sweep starts (0 for power)
    property real major: 10             // one number every ...
    property int minors: 5              // small ticks between two numbers
    property real startAngle: 135
    property real sweepAngle: 270
    property color color: AppTheme.accent
    property int labelSize: 18
    property real thickness: 12

    readonly property real r: width / 2
    readonly property real shown: Math.max(from, Math.min(to, smooth))
    property real smooth: value

    Behavior on smooth {
        SmoothedAnimation {
            velocity: (root.to - root.from) * 2.2
            duration: 180
        }
    }

    function angle(v) {
        return startAngle + (v - from) / (to - from) * sweepAngle;
    }

    readonly property real a0: angle(origin)
    readonly property real a1: angle(shown)

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        // Track
        ShapePath {
            fillColor: "transparent"
            strokeColor: AppTheme.panelHi
            strokeWidth: root.thickness
            capStyle: ShapePath.FlatCap

            PathAngleArc {
                centerX: root.r
                centerY: root.r
                radiusX: root.r - root.thickness / 2
                radiusY: radiusX
                startAngle: root.startAngle
                sweepAngle: root.sweepAngle
            }
        }

        // Soft fill behind the numbers
        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.alpha(root.color, 0.17)
            strokeWidth: root.r * 0.34
            capStyle: ShapePath.FlatCap

            PathAngleArc {
                centerX: root.r
                centerY: root.r
                radiusX: root.r - root.thickness - root.r * 0.17
                radiusY: radiusX
                startAngle: root.a0
                sweepAngle: root.a1 - root.a0
            }
        }

        // Bright edge
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.color
            strokeWidth: root.thickness
            capStyle: ShapePath.FlatCap

            PathAngleArc {
                centerX: root.r
                centerY: root.r
                radiusX: root.r - root.thickness / 2
                radiusY: radiusX
                startAngle: root.a0
                sweepAngle: root.a1 - root.a0
            }
        }
    }

    // Ticks
    Repeater {
        model: Math.round((root.to - root.from) / root.major) * root.minors + 1

        Item {
            required property int index
            readonly property bool isMajor: index % root.minors === 0
            anchors.fill: parent
            rotation: root.angle(root.from + index * root.major / root.minors)

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: root.thickness + 5
                width: parent.isMajor ? 13 : 6
                height: parent.isMajor ? 3 : 2
                antialiasing: true
                color: parent.isMajor ? AppTheme.text : AppTheme.faint
            }
        }
    }

    // Numbers
    Repeater {
        model: Math.round((root.to - root.from) / root.major) + 1

        Txt {
            required property int index
            readonly property real v: root.from + index * root.major
            readonly property real a: root.angle(v) * Math.PI / 180
            readonly property real dist: root.r - root.thickness - 24 - root.labelSize * 0.55
            text: Math.abs(v)
            font.pixelSize: root.labelSize
            color: v <= root.shown + 0.01 && v >= root.origin - 0.01 ? AppTheme.text : AppTheme.dim
            x: root.r + Math.cos(a) * dist - width / 2
            y: root.r + Math.sin(a) * dist - height / 2
        }
    }

    // Needle: a short bright mark at the end of the sweep
    Item {
        anchors.fill: parent
        rotation: root.a1

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: -2
            width: root.thickness + 16
            height: 4
            antialiasing: true
            color: AppTheme.text
        }
    }
}
