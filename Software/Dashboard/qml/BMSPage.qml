import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Dashboard

Rectangle {
    id: debugRoot
    width: 1280
    height: 720
    color: AppTheme.colorNeut0

    // Cell voltage limits (LiFePO4)
    readonly property real cellWarnHigh: 3.60
    readonly property real cellAlertHigh: 3.65
    readonly property real cellWarnLow: 3.00
    readonly property real cellAlertLow: 2.80

    // Cell data (16 voltages in volts, empty list shows --)
    readonly property var cellVoltages: {
        let c = UsbDashReceiver.dashData.cellVoltages
        return (c !== undefined && c.length > 0) ? c : []
    }
    
    readonly property var cellLowestVoltages: recordList(
                                                  UsbDashReceiver.dashData.cellLowestVoltages)
    readonly property var cellHighestVoltages: recordList(
                                                   UsbDashReceiver.dashData.cellHighestVoltages)

    // Min, max, average and delta of the cells
    readonly property real cellMin: cellVoltages.length > 0 ? Math.min.apply(
                                                                  null,
                                                                  cellVoltages) : NaN
    readonly property real cellMax: cellVoltages.length > 0 ? Math.max.apply(
                                                                  null,
                                                                  cellVoltages) : NaN
    readonly property real cellDeltaMv: (cellVoltages.length > 0) ? (cellMax - cellMin) * 1000 : NaN

    readonly property real cellMean: {
        if (cellVoltages.length === 0)
            return NaN
        let sum = 0
        for (var i = 0; i < cellVoltages.length; i++)
            sum += cellVoltages[i]
        return sum / cellVoltages.length
    }

    // Bar chart: +-barSpanV around the average, flat bars = balanced pack
    readonly property real barSpanV: 0.150
    // Deviation where a bar starts turning red / is fully red
    readonly property real devStartV: 0.015
    readonly property real devFullV: 0.030

    // Color for one cell voltage: too high or too low is a problem
    function cellColor(v) {
        if (isNaN(v))
            return AppTheme.colorNeut60
        if (v >= cellAlertHigh || v <= cellAlertLow)
            return AppTheme.colorAlert
        if (v >= cellWarnHigh || v <= cellWarnLow)
            return AppTheme.colorWarn
        return AppTheme.colorNeut100
    }

    // Blue when close to the pack average, fading to red as it drifts away.
    // Absolute limits always force full red.
    function cellBarColor(v) {
        if (isNaN(v) || isNaN(cellMean))
            return AppTheme.colorNeut30
        if (v >= cellAlertHigh || v <= cellAlertLow)
            return AppTheme.colorAlert
        let d = Math.abs(v - cellMean)
        let t = Math.min(Math.max((d - devStartV) / (devFullV - devStartV), 0),
                         1)
        let a = AppTheme.colorPrm
        let b = AppTheme.colorAlert
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t,
                       a.b + (b.b - a.b) * t, 1)
    }

    // Bar height as 0..1 around the average (0.5 = on the average)
    function cellRatio(v) {
        if (isNaN(v) || isNaN(cellMean))
            return 0
        return Math.min(Math.max(0.5 + (v - cellMean) / (2 * barSpanV), 0), 1)
    }

    // Converts a record list, 65535 mV or 0 becomes NaN
    function recordList(list) {
        if (list === undefined || list.length === 0)
            return []
        let out = []
        for (let i = 0; i < list.length; i++) {
            let v = Number(list[i])
            out.push((v > 0 && v < 10) ? v : NaN)
        }
        return out
    }

    // Like cellRatio, but NaN stays NaN so the marker is hidden
    function recordRatio(v) {
        if (isNaN(v) || isNaN(cellMean))
            return NaN
        return cellRatio(v)
    }

    function volts(v) {
        return isNaN(v) ? "--" : Number(v).toFixed(3)
    }

    // BMS protection bits (bit 0 first), same order as the JBD protection word
    readonly property var protectionNames: ["Cell OV", "Cell UV", "Pack OV", "Pack UV", "Chg OT", "Chg UT", "Dsg OT", "Dsg UT", "Chg OC", "Dsg OC", "Short", "AFE error", "SW lock", "Chg timeout", "Dsg timeout", "FET OT"]
    readonly property int protFlags: Number(
                                         UsbDashReceiver.dashData.bmsProtectionFlags)
    readonly property int fetStatus: Number(
                                         UsbDashReceiver.dashData.bmsFetStatus)
    readonly property var protCounts: UsbDashReceiver.dashData.bmsProtectionCounts

    // Only flags that are active now or have triggered, active first, then by count
    readonly property var protRows: {
        let rows = []
        for (let bit = 0; bit < 16; bit++) {
            let active = UsbDashReceiver.dashData.isBmsOk
                && ((protFlags >> bit) & 1) === 1
            let count = protCount(bit)
            if (active || count > 0)
                rows.push({ "bit": bit, "active": active, "count": count })
        }
        rows.sort(function (x, y) {
            if (x.active !== y.active)
                return x.active ? -1 : 1
            return y.count - x.count
        })
        return rows
    }

    function protCount(bit) {
        let c = protCounts
        if (c === undefined || bit >= c.length)
            return 0
        let n = Number(c[bit])
        return isNaN(n) ? 0 : n
    }


    // Content
    RowLayout {
        id: content
        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            margins: 10
        }
        spacing: 10

        // Left
        Column {
            Layout.preferredWidth: 175
            Layout.fillHeight: true
            spacing: 10

            StatCard {
                labelText: "Voltage"
                valueText: UsbDashReceiver.dashData.isBmsOk ? Number(
                                                                  UsbDashReceiver.dashData.bmsVoltage).toFixed(
                                                                  1) : "--"
                unitText: "V"
            }
            StatCard {
                labelText: "Current"
                valueText: UsbDashReceiver.dashData.isBmsOk ? Number(
                                                                  UsbDashReceiver.dashData.bmsCurrent).toFixed(
                                                                  1) : "--"
                unitText: "A"
            }

            // MOSFET state
            Row {
                spacing: 12
                Repeater {
                    model: ["CHG", "DSG"]
                    Row {
                        spacing: 4
                        Rectangle {
                            width: 10
                            height: 10
                            radius: 5
                            anchors.verticalCenter: parent.verticalCenter
                            color: !UsbDashReceiver.dashData.isBmsOk ? AppTheme.colorNeut30 : ((debugRoot.fetStatus >> index) & 1) ? AppTheme.colorPrm : AppTheme.colorAlert
                        }
                        Text {
                            text: modelData
                            color: AppTheme.colorNeut70
                            font.pixelSize: AppTheme.sizeExtraSmall
                            font.family: AppTheme.fontMono
                        }
                    }
                }
            }

            // Protection flags: active first, then by count
            Flickable {
                id: protFlick
                width: parent.width
                height: parent.height - y
                clip: true
                contentWidth: width
                contentHeight: protColumn.height
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }

                Column {
                    id: protColumn
                    width: protFlick.width - 12
                    spacing: 2

                    Text {
                        text: "Protection"
                        color: AppTheme.colorNeut100
                        font.pixelSize: AppTheme.sizeSmall
                        font.bold: true
                    }

                    Text {
                        visible: debugRoot.protRows.length === 0
                        text: "None"
                        color: AppTheme.colorNeut60
                        font.pixelSize: AppTheme.sizeExtraSmall
                    }

                    Repeater {
                        model: debugRoot.protRows

                        RowLayout {
                            required property var modelData

                            width: protColumn.width
                            height: 18
                            spacing: 6

                            Rectangle {
                                Layout.preferredWidth: 8
                                Layout.preferredHeight: 8
                                radius: 4
                                color: modelData.active ? AppTheme.colorAlert : AppTheme.colorNeut30
                            }
                            Text {
                                Layout.fillWidth: true
                                text: debugRoot.protectionNames[modelData.bit]
                                color: modelData.active ? AppTheme.colorAlert : AppTheme.colorNeut70
                                font.pixelSize: AppTheme.sizeExtraSmall
                                elide: Text.ElideRight
                            }
                            Text {
                                text: modelData.count
                                color: modelData.count > 0 ? AppTheme.colorWarn : AppTheme.colorNeut60
                                font.pixelSize: AppTheme.sizeExtraSmall
                                font.family: AppTheme.fontMono
                            }
                        }
                    }
                }
            }
        }

        // Separator left to middle
        Rectangle {
            Layout.preferredWidth: 1
            Layout.fillHeight: true
            color: AppTheme.colorNeut30
        }

        // Middle
        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 300
            Layout.fillHeight: true
            spacing: 10

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                color: AppTheme.colorCardBg

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: UsbDashReceiver.dashData.isBmsOk ? "AVG " + debugRoot.volts(
                                                                         debugRoot.cellMean) + " V   ±" + (debugRoot.barSpanV * 1000).toFixed(
                                                                         0) + " mV" : "--"
                            color: AppTheme.colorNeut70
                            font.pixelSize: AppTheme.sizeExtraSmall
                            font.family: AppTheme.fontMono
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 0

                        // One bar per cell
                        Repeater {
                            model: 16

                            CellBar {
                                readonly property real cellVoltage: index < debugRoot.cellVoltages.length ? debugRoot.cellVoltages[index] : NaN
                                readonly property real cellLowestVoltage: index < debugRoot.cellLowestVoltages.length ? debugRoot.cellLowestVoltages[index] : NaN
                                readonly property real cellHighestVoltage: index < debugRoot.cellHighestVoltages.length ? debugRoot.cellHighestVoltages[index] : NaN

                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                cellIndex: index
                                barColor: debugRoot.cellBarColor(cellVoltage)
                                ratio: debugRoot.cellRatio(cellVoltage)
                                lowRatio: debugRoot.recordRatio(cellLowestVoltage)
                                highRatio: debugRoot.recordRatio(cellHighestVoltage)
                            }
                        }
                    }
                }
            }

            // Min, max and delta
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                CellStat {
                    Layout.fillWidth: true
                    labelText: "MIN CELL"
                    valueText: debugRoot.volts(debugRoot.cellMin)
                    unitText: "V"
                    valueColor: debugRoot.cellColor(debugRoot.cellMin)
                }
                CellStat {
                    Layout.fillWidth: true
                    labelText: "MAX CELL"
                    valueText: debugRoot.volts(debugRoot.cellMax)
                    unitText: "V"
                    valueColor: debugRoot.cellColor(debugRoot.cellMax)
                }
                CellStat {
                    Layout.fillWidth: true
                    labelText: "DELTA"
                    valueText: isNaN(
                                   debugRoot.cellDeltaMv) ? "--" : Number(
                                                                debugRoot.cellDeltaMv).toFixed(
                                                                0)
                    unitText: "mV"
                }
            }
        }

        Rectangle {
            Layout.preferredWidth: 1
            Layout.fillHeight: true
            color: AppTheme.colorNeut30
        }

        // Right
        ColumnLayout {
            Layout.preferredWidth: 220
            Layout.fillHeight: true
            spacing: 20

            Text {
                text: "Temperature"
                color: AppTheme.colorNeut100
                font.pixelSize: AppTheme.sizeSmall
                font.bold: true
            }

            // Temperature bars
            Repeater {
                model: 3

                TempBar {
                    required property int index

                    Layout.fillWidth: true
                    labelText: "Battery temp " + (index + 1)
                    value: Number(
                               UsbDashReceiver.dashData.packTemperatures[index])
                    warnAt: 45
                    alertAt: 55
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: AppTheme.colorNeut30
            }

            Item {
                Layout.fillHeight: true
                Layout.fillWidth: true
            }

            // Run time
            Text {
                Layout.alignment: Qt.AlignRight | Qt.AlignBottom
                Layout.rightMargin: 10
                Layout.bottomMargin: 10

                color: AppTheme.colorNeut60
                font.pixelSize: AppTheme.sizeExtraSmall
                font.family: AppTheme.fontMono

                text: {
                    // Milli to sec
                    let totalSeconds = Math.floor(
                            UsbDashReceiver.dashData.tickMs / 1000)

                    // Get hours, minute, seconds
                    let h = Math.floor(totalSeconds / 3600)
                    let m = Math.floor((totalSeconds % 3600) / 60)
                    let s = totalSeconds % 60

                    // Format
                    let hStr = h.toString().padStart(2, '0')
                    let mStr = m.toString().padStart(2, '0')
                    let sStr = s.toString().padStart(2, '0')

                    return hStr + ":" + mStr + ":" + sStr
                }
            }
        }
    }

    Rectangle {
        anchors.fill: content
        visible: UsbDashReceiver.isConnected
                 && !UsbDashReceiver.dashData.isBmsOk
        color: Qt.rgba(0, 0, 0, 0.75)

        Text {
            anchors.centerIn: parent
            text: "BMS LOST"
            color: AppTheme.colorAlert
            font.pixelSize: AppTheme.sizeHeader
            font.bold: true
        }
    }
}
