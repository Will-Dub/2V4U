import QtQuick
import QtQuick.Shapes
import Dashboard

// Slanted block, the shape used all over the dash
Item {
    id: root
    property color color: AppTheme.panelHi
    property color border: "transparent"
    property real lean: height * 0.35

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.color
            strokeColor: root.border
            strokeWidth: root.border.a > 0 ? 1.5 : -1
            startX: root.lean
            startY: 0

            PathLine {
                x: root.width
                y: 0
            }

            PathLine {
                x: root.width - root.lean
                y: root.height
            }

            PathLine {
                x: 0
                y: root.height
            }

            PathLine {
                x: root.lean
                y: 0
            }
        }
    }
}
