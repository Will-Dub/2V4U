import QtQuick
import Dashboard

// Slides down when a new fault or warning shows up. Tap to hide it.
Item {
    id: root
    property bool open: false
    readonly property string key: Kart.faults.map(f => f.name).join()
    readonly property var first: Kart.worst
    readonly property color tone: Kart.hasFault ? AppTheme.alert : AppTheme.warn

    onKeyChanged: {
        open = key !== "";
        hideWarning.stop();
        if (open && !Kart.hasFault)
            hideWarning.start();
    }

    Timer {
        id: hideWarning
        interval: 6000
        onTriggered: root.open = false
    }

    // Keep the last text while the sheet slides out
    property string shownName
    property string shownHelp
    property color shownTone
    onFirstChanged: if (first) {
        shownName = first.name;
        shownHelp = Kart.faultHelp[first.name] || "";
        shownTone = tone;
    }

    width: 800
    height: 128
    y: open ? 0 : -height
    visible: y > -height

    Behavior on y {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.shownTone

        Icon {
            x: 30
            anchors.verticalCenter: parent.verticalCenter
            name: "warning"
            size: 68
            color: AppTheme.bg
        }

        Txt {
            x: 126
            y: 14
            text: root.shownName
            color: AppTheme.bg
            font.family: AppTheme.fontBlack
            font.pixelSize: 40
        }

        Txt {
            x: 126
            y: 64
            width: 590
            wrapMode: Text.WordWrap
            text: root.shownHelp
            color: AppTheme.bg
            font.pixelSize: 21
        }

        Icon {
            anchors {
                right: parent.right
                rightMargin: 20
                top: parent.top
                topMargin: 18
            }
            name: "close"
            size: 26
            color: AppTheme.bg
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.open = false
    }
}
