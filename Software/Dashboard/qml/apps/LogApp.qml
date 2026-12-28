import QtQuick
import QtQuick.Layouts
import Dashboard

AppFrame {
    id: root
    title: "Log"
    property bool follow: true

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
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

        RowLayout {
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
}
