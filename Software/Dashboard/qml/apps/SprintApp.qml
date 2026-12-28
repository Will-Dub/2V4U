import QtQuick
import QtQuick.Layouts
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

    RowLayout {
        anchors.fill: parent
        spacing: 24

        // Left: target, time and best
        ColumnLayout {
            Layout.preferredWidth: 430
            Layout.maximumWidth: 430        // the time never moves the graph
            Layout.alignment: Qt.AlignTop
            spacing: 16

            RowLayout {
                spacing: 2

                Repeater {
                    model: [20, 30, 40]

                    PushButton {
                        required property int modelData
                        Layout.preferredWidth: 126
                        text: "0 – " + modelData
                        selected: SprintTimer.target === modelData
                        onClicked: SprintTimer.target = modelData
                    }
                }
            }

            Txt {
                text: root.message
                color: SprintTimer.state === "done" && SprintTimer.isRecord ? AppTheme.accent : AppTheme.dim
                font.pixelSize: 24
            }

            RowLayout {
                spacing: 8

                BigTxt {
                    Layout.alignment: Qt.AlignBaseline
                    text: SprintTimer.time.toFixed(2)
                    font.pixelSize: 156
                    color: SprintTimer.state === "run" ? AppTheme.accent : AppTheme.text
                }

                Txt {
                    Layout.alignment: Qt.AlignBaseline
                    text: "s"
                    color: AppTheme.dim
                    font.pixelSize: 36
                }
            }

            RowLayout {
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
        }

        // Right: speed curve of the last run
        Item {
            id: plot
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 12
            Layout.leftMargin: 24           // room for the speeds
            Layout.bottomMargin: 28         // room for the seconds

            readonly property real tMax: Math.max(4, Math.ceil(SprintTimer.time))

            // Where a time and a speed are on the graph
            function px(t) {
                return width * Math.min(1, t / tMax);
            }

            function py(v) {
                return height * (1 - Math.min(1, v / SprintTimer.target));
            }

            // Speed lines
            Repeater {
                model: SprintTimer.target / 10 + 1

                Rectangle {
                    id: speedLine
                    required property int index
                    y: plot.py(index * 10)
                    width: plot.width
                    height: 1.5
                    color: AppTheme.line

                    Txt {
                        anchors {
                            right: parent.left
                            rightMargin: 6
                            verticalCenter: parent.verticalCenter
                        }
                        text: speedLine.index * 10
                        color: AppTheme.dim
                        font.pixelSize: 15
                    }
                }
            }

            // Seconds
            Repeater {
                model: plot.tMax + 1

                Item {
                    id: second
                    required property int index
                    visible: plot.tMax <= 10 || index % 5 === 0
                    x: plot.px(index)
                    height: plot.height

                    Txt {
                        anchors {
                            top: parent.bottom
                            topMargin: 6
                            horizontalCenter: parent.horizontalCenter
                        }
                        text: second.index + "s"
                        color: AppTheme.dim
                        font.pixelSize: 15
                    }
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
                        path: SprintTimer.trace.map(p => Qt.point(plot.px(p.t), plot.py(p.v)))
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
}
