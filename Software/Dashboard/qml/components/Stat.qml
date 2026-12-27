import QtQuick
import Dashboard

// Small label on top, value + unit under it
Column {
    id: root
    property string label
    property string value
    property string unit
    property color color: AppTheme.text
    property int size: 28
    property bool live: false       // comes from the VCU: shows -- while offline

    spacing: -2

    Txt {
        text: root.label
        color: AppTheme.dim
        font.pixelSize: 14
    }

    Row {
        spacing: 4

        Txt {
            id: valueText
            text: root.live && !Kart.online ? "--" : root.value
            color: root.color
            font.pixelSize: root.size
        }

        Txt {
            text: root.unit
            color: AppTheme.dim
            font.family: AppTheme.fontMedium
            font.pixelSize: Math.max(13, root.size * 0.5)
            anchors.baseline: valueText.baseline
        }
    }
}
