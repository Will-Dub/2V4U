import QtQuick
import Dashboard

Slant {
    id: root
    property string text
    property bool selected: false
    signal clicked

    width: 120
    height: 44
    lean: 10
    color: area.pressed ? AppTheme.accent : selected ? AppTheme.accent : AppTheme.panelHi

    Txt {
        anchors.centerIn: parent
        text: root.text
        color: area.pressed || root.selected ? AppTheme.bg : AppTheme.text
        font.pixelSize: 18
    }

    MouseArea {
        id: area
        anchors.fill: parent
        onClicked: root.clicked()
    }
}
