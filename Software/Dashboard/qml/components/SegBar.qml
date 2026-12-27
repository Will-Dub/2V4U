import QtQuick
import Dashboard

// Bar made of slanted segments
Row {
    id: root
    property real value: 0          // 0..1
    property int count: 10
    property color color: AppTheme.accent
    property real segmentWidth: 12

    spacing: -1

    Repeater {
        model: root.count

        Slant {
            required property int index
            width: root.segmentWidth
            height: root.height
            lean: height * 0.35
            color: index < Math.round(root.value * root.count) ? root.color : AppTheme.panelHi
        }
    }
}
