import QtQuick
import QtQuick.Layouts
import Dashboard

// Slides down when a new fault or warning shows up. Tap to hide it.
Rectangle {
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

    // Slide: 0 = hidden above the screen, 1 = fully shown
    property real slide: open ? 1 : 0
    y: height * (slide - 1)
    visible: slide > 0

    Behavior on slide {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    height: content.implicitHeight + 32
    color: shownTone

    RowLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 16
        anchors.leftMargin: 30
        spacing: 28

        Icon {
            name: "warning"
            size: 68
            color: AppTheme.bg
        }

        ColumnLayout {
            spacing: 4

            BigTxt {
                text: root.shownName
                color: AppTheme.bg
                font.pixelSize: 40
            }

            Txt {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: root.shownHelp
                color: AppTheme.bg
                font.pixelSize: 21
            }
        }

        Icon {
            Layout.alignment: Qt.AlignTop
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
