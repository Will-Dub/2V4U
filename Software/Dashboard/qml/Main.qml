import QtQuick
import QtQuick.Controls
import Dashboard

Window {
    id: window
    width: 800
    height: 480
    visible: true
    color: "black"
    title: "2V4U"

    // Singletons start on first use: start the log now to miss nothing
    Component.onCompleted: LogStore.lines.clear()

    Shortcut {
        sequence: "F11"
        onActivated: window.visibility = window.visibility === Window.FullScreen ? Window.Windowed : Window.FullScreen
    }

    Shortcut {
        sequence: "Escape"
        onActivated: drawer.open ? drawer.open = false : stage.closeApp()
    }

    Shortcut {
        sequence: "Left"
        onActivated: cluster.card = Math.max(0, cluster.card - 1)
    }

    Shortcut {
        sequence: "Right"
        onActivated: cluster.card = Math.min(cluster.cardCount - 1, cluster.card + 1)
    }

    Shortcut {
        sequence: "Up"
        onActivated: drawer.open = true
    }

    // Everything is drawn at 800 x 480, then scaled to the window
    Rectangle {
        id: stage
        width: 800
        height: 480
        anchors.centerIn: parent
        scale: Math.min(window.width / width, window.height / height)
        color: AppTheme.bg
        clip: true

        property string app: ""

        // Slide: 0 = app hidden under the screen, 1 = fully shown
        property real appSlide: app !== "" ? 1 : 0

        Behavior on appSlide {
            NumberAnimation {
                duration: 240
                easing.type: Easing.OutCubic
            }
        }

        readonly property var appFiles: ({
                battery: "apps/BatteryApp.qml",
                sprint: "apps/SprintApp.qml",
                trip: "apps/TripApp.qml",
                system: "apps/SystemApp.qml",
                log: "apps/LogApp.qml",
                settings: "apps/SettingsApp.qml"
            })

        function openApp(name) {
            drawer.open = false;
            appLoader.source = Qt.resolvedUrl(appFiles[name]);
            app = name;
        }

        function closeApp() {
            app = "";
        }

        Cluster {
            id: cluster
            anchors.fill: parent
            visible: stage.appSlide < 1
            onOpenApps: drawer.open = true
            onOpenFaults: stage.openApp("system")
        }

        AppDrawer {
            id: drawer
            anchors.fill: parent
            onLaunch: name => stage.openApp(name)
        }

        // Apps slide up over the driving screen
        Loader {
            id: appLoader
            width: parent.width
            height: parent.height
            y: height * (1 - stage.appSlide)
            visible: stage.appSlide > 0
            onVisibleChanged: if (!visible)
                source = ""
        }

        Connections {
            target: appLoader.item

            function onClosed() {
                stage.closeApp();
            }
        }

        FaultSheet {
            width: parent.width
        }

        // Start animation
        Rectangle {
            id: splash
            anchors.fill: parent
            color: AppTheme.bg

            Txt {
                id: logo
                anchors.centerIn: parent
                text: "2V4U"
                font.family: AppTheme.fontBlack
                font.pixelSize: 150
            }

            Slant {
                id: logoBar
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    top: logo.bottom
                    topMargin: -14
                }
                height: 12
                width: 0
                color: AppTheme.accent
            }
        }

        SequentialAnimation {
            running: true

            NumberAnimation {
                target: logoBar
                property: "width"
                from: 12
                to: 360
                duration: 500
                easing.type: Easing.OutCubic
            }

            PauseAnimation {
                duration: 350
            }

            NumberAnimation {
                target: splash
                property: "opacity"
                to: 0
                duration: 200
            }

            ScriptAction {
                script: splash.visible = false
            }

            NumberAnimation {
                target: cluster
                property: "sweep"
                from: 0
                to: 1
                duration: 550
                easing.type: Easing.InOutQuad
            }

            NumberAnimation {
                target: cluster
                property: "sweep"
                to: 0
                duration: 550
                easing.type: Easing.InOutQuad
            }

            ScriptAction {
                script: cluster.sweep = -1
            }
        }
    }
}
