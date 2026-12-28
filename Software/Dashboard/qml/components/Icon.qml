import QtQuick
import QtQuick.Effects
import Dashboard

// White SVG from assets/icons, painted in the color you want
Item {
    id: root

    property string name
    property color color: AppTheme.text
    property real size: 24

    implicitWidth: size
    implicitHeight: size

    Image {
        id: image
        anchors.fill: parent
        source: root.name ? "qrc:/assets/icons/" + root.name + ".svg" : ""
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        visible: false
    }

    MultiEffect {
        anchors.fill: image
        source: image
        colorization: 1
        colorizationColor: root.color
    }
}
