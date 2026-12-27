import QtQuick
import QtQuick.Shapes
import Dashboard

AppFrame {
    id: root
    title: "Sprint"

    readonly property string message: {
        if (!Kart.online)
            return "Waiting for the VCU";
        switch (SprintTimer.state) {
        case "ready":
            return "Ready. Go when you want";
        case "run":
            return "Go";
        case "done":
            return SprintTimer.isRecord ? "New record" : "Finished";
        default:
            return "Stop the kart first";
        }
    }

    Row {
        x: 22
        y: 18
        spacing: 2

        Repeater {
            model: [20, 30, 40]

            PushButton {
                required property int modelData
                width: 126
                text: "0 – " + modelData
                selected: SprintTimer.target === modelData
                onClicked: SprintTimer.target = modelData
            }
        }
    }

    Txt {
        x: 22
        y: 84
        text: root.message
        color: SprintTimer.state === "done" && SprintTimer.isRecord ? AppTheme.accent : AppTheme.dim
        font.pixelSize: 24
    }

    Row {
        x: 18
        y: 104
        spacing: 8

        Txt {
            id: timeText
            text: SprintTimer.time.toFixed(2)
            font.family: AppTheme.fontBlack
            font.pixelSize: 168
            color: SprintTimer.state === "run" ? AppTheme.accent : AppTheme.text
        }

        Txt {
            text: "s"
            color: AppTheme.dim
            font.pixelSize: 36
            anchors.baseline: timeText.baseline
        }
    }

    Row {
        x: 22
        y: 336
        spacing: 40

        Stat {
            label: "Best"
            value: isNaN(SprintTimer.best) ? "--" : SprintTimer.best.toFixed(2)
            unit: "s"
            size: 40
            color: AppTheme.accent
        }

        Stat {
            live: true
            label: "Speed"
            value: Math.round(Kart.speed)
            unit: "km/h"
            size: 40
        }
    }

    // Speed curve of the last run
    Item {
        id: plot
        x: 470
        y: 24
        width: 300
        height: 340
        readonly property real tMax: Math.max(4, Math.ceil(SprintTimer.time))

        Repeater {
            model: SprintTimer.target / 10 + 1

            Item {
                required property int index
                y: plot.height * (1 - index * 10 / SprintTimer.target)

                Rectangle {
                    width: plot.width
                    height: 1.5
                    color: AppTheme.line
                }

                Txt {
                    x: -30
                    y: -11
                    width: 24
                    horizontalAlignment: Text.AlignRight
                    text: parent.index * 10
                    color: AppTheme.dim
                    font.pixelSize: 15
                }
            }
        }

        Repeater {
            model: plot.tMax + 1

            Txt {
                required property int index
                visible: plot.tMax <= 10 || index % 5 === 0
                x: plot.width * index / plot.tMax - width / 2
                y: plot.height + 6
                text: index + "s"
                color: AppTheme.dim
                font.pixelSize: 15
            }
        }

        Shape {
            anchors.fill: parent
            visible: SprintTimer.trace.length > 1
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: AppTheme.accent
                strokeWidth: 5
                fillColor: "transparent"
                joinStyle: ShapePath.RoundJoin

                PathPolyline {
                    path: SprintTimer.trace.map(p => Qt.point(plot.width * Math.min(1, p.t / plot.tMax), plot.height * (1 - Math.min(1, p.v / SprintTimer.target))))
                }
            }
        }

        Txt {
            anchors.centerIn: parent
            visible: SprintTimer.trace.length < 2
            text: "Your run shows up here"
            color: AppTheme.faint
            font.family: AppTheme.fontMedium
            font.pixelSize: 18
        }
    }
}
