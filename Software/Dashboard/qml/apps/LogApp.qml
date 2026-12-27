import QtQuick
import Dashboard

AppFrame {
    id: root
    title: "Log"
    property bool follow: true

    Rectangle {
        x: 16
        y: 12
        width: 768
        height: 344
        color: AppTheme.panel

        Txt {
            anchors.centerIn: parent
            visible: LogStore.lines.count === 0
            text: "VCU messages show up here"
            color: AppTheme.faint
            font.pixelSize: 18
        }

        ListView {
            id: list
            anchors {
                fill: parent
                margins: 10
            }
            clip: true
            model: LogStore.lines
            boundsBehavior: Flickable.StopAtBounds
            onContentHeightChanged: if (root.follow && !moving)
                positionViewAtEnd()
            onMovementEnded: root.follow = atYEnd
            Component.onCompleted: positionViewAtEnd()
            delegate: Text {
                required property string line
                width: list.width
                text: line
                textFormat: Text.StyledText
                wrapMode: Text.WrapAnywhere
                color: AppTheme.dim
                font.family: "monospace"
                font.pixelSize: 14
            }
        }
    }

    Row {
        x: 16
        y: 366
        spacing: 4

        PushButton {
            text: "Clear"
            onClicked: LogStore.lines.clear()
        }

        PushButton {
            text: "Follow"
            selected: root.follow
            onClicked: {
                root.follow = !root.follow;
                if (root.follow)
                    list.positionViewAtEnd();
            }
        }
    }
}
