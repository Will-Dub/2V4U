pragma Singleton

import QtQuick
import QtCore
import Dashboard

// Everything the screens need, computed in one place.
// Screens read Kart.xxx and never talk to the receiver themselves.
Item {
    id: root

    // Kart setup
    readonly property int polePairs: 5              // the VESC sends electrical rpm
    readonly property real gearboxRatio: 2.35
    readonly property int frontTeeth: 12
    readonly property real wheelDiameterM: 0.28
    readonly property real packWh: 1580
    readonly property real maxSpeed: 60
    readonly property real maxPowerKw: 6
    readonly property real maxRegenKw: 2

    // Saved settings
    property alias rearTeeth: store.rearTeeth
    property alias accentIndex: store.accentIndex
    property alias odoKm: store.odoKm
    readonly property var accents: ["#FF6A13", "#FFC400", "#FF3B4E", "#35C6F4", "#7DDC2A"]

    Settings {
        id: store
        category: "dash"
        property int rearTeeth: 18
        property int accentIndex: 0
        property real odoKm: 0
    }

    Binding {
        target: AppTheme
        property: "accent"
        value: root.accents[root.accentIndex]
    }

    // Live data
    property bool demo: false
    property var demoData: null
    readonly property bool online: demo || UsbDashReceiver.isConnected
    readonly property var d: demo && demoData ? demoData : UsbDashReceiver.isConnected ? UsbDashReceiver.dashData : blank

    // Used while offline, so old values never look like live ones
    readonly property var blank: ({
            tickMs: 0,
            stateStr: "",
            vcuFaultFlags: 0,
            activeFaults: [],
            rpm: 0,
            motorTemp: NaN,
            mosfetTemp: NaN,
            motorCurrent: 0,
            inputCurrent: 0,
            inputVoltage: 0,
            canRxCount: 0,
            canTxCount: 0,
            canTxFailCount: 0,
            accelX: 0,
            accelY: 0,
            accelZ: 0,
            throttlePercent: 0,
            targetAmp: 0,
            isKeyOn: false,
            isBrakePressed: false,
            isStartPressed: false,
            isEStopPressed: false,
            isForwardDirection: false,
            isThrottleValid: false,
            isMotorEnabled: false,
            isPrechargeOn: false,
            isContactorOn: false,
            isBmsOk: false,
            bmsVoltage: 0,
            bmsCurrent: 0,
            bmsSocPercent: 0,
            bmsProtectionFlags: 0,
            bmsFetStatus: 0,
            cellVoltages: [],
            cellLowestVoltages: [],
            cellHighestVoltages: [],
            packTemperatures: [NaN, NaN, NaN],
            bmsProtectionCounts: []
        })

    readonly property real gearRatio: gearboxRatio * rearTeeth / frontTeeth
    readonly property real motorRpm: Math.abs(d.rpm) / polePairs
    readonly property real speed: rpmToSpeed(motorRpm)
    readonly property real powerKw: d.inputVoltage * d.inputCurrent / 1000
    readonly property int soc: d.bmsSocPercent
    readonly property string state: online ? d.stateStr : "OFFLINE"
    readonly property bool moving: online && speed > 3

    readonly property real packTemp: {
        let hottest = NaN;
        for (const t of d.packTemperatures)
            if (!isNaN(t) && (isNaN(hottest) || t > hottest))
                hottest = t;
        return hottest;
    }

    readonly property string stateHint: {
        switch (state) {
        case "OFFLINE":
            return "Waiting for the VCU";
        case "INIT":
            return "Starting";
        case "STANDBY":
            return "Press START";
        case "PRECHARGE":
            return "Charging the capacitors";
        case "SHUTDOWN":
            return "Opening the contactor";
        case "FAULT":
            return "Motor off";
        case "SLEEP":
            return "Key off";
        default:
            return "";
        }
    }

    function rpmToSpeed(rpm) {
        return rpm / gearRatio * Math.PI * wheelDiameterM * 60 / 1000;
    }

    // Faults
    readonly property var faults: online ? d.activeFaults : []
    readonly property var worst: {          // a real fault goes before a warning
        for (const f of faults)
            if (f.isFault)
                return f;
        return faults.length > 0 ? faults[0] : null;
    }
    readonly property bool hasFault: worst !== null && worst.isFault

    readonly property var faultHelp: ({
            "ESTOP": "Release the E-stop, then turn the key off and on.",
            "THROTTLE INVALID": "Check the throttle plug and its 5 V.",
            "PRECHARGE TIMEOUT": "Check the precharge relay, the resistor and the VESC wires.",
            "CONTACTOR STUCK": "The contactor did not open. Unplug the battery.",
            "VESC CURRENT STUCK": "Current kept flowing. Unplug the battery.",
            "VESC LOST": "No CAN messages. Check CANH, CANL and the VESC power.",
            "VESC LOW VOLTAGE": "Battery is low or a connection is bad.",
            "VESC HIGH CURRENT": "Motor current too high. Check the VESC limits.",
            "VESC HIGH TEMP": "Motor or controller too hot. Let it cool down.",
            "BMS LOST": "No answer from the BMS. Check its cable.",
            "BMS CELL DELTA": "One cell is far from the others. Open the Battery app.",
            "BMS HIGH CURRENT": "Too much battery current.",
            "BMS PROTECTION": "The BMS cut the power. Open the Battery app.",
            "BMS LOW VOLTAGE": "Battery is empty. Charge it.",
            "BMS HIGH TEMP": "Battery too hot. Stop and let it cool down."
        })

    // Trip
    property real tripKm: 0
    property real tripWh: 0
    property real regenWh: 0
    property real tripSeconds: 0
    property real topSpeed: 0
    property real peakKw: 0
    readonly property real whPerKm: tripKm >= 0.2 ? tripWh / tripKm : NaN
    readonly property real rangeKm: whPerKm > 1 ? packWh * soc / 100 / whPerKm : NaN

    function resetTrip() {
        tripKm = tripWh = regenWh = tripSeconds = topSpeed = peakKw = 0;
    }

    // Runs once per VCU message
    property real lastMs: 0

    function step() {
        const now = d.tickMs;
        const v = speed;
        const dt = (now - lastMs) / 1000;

        if (now < lastMs) {                 // the VCU restarted
            SprintTimer.reset();
        } else if (dt > 0 && dt < 1) {
            const km = v * dt / 3600;
            const wh = powerKw * 1000 * dt / 3600;
            tripKm += km;
            tripWh += wh;
            if (wh < 0)
                regenWh -= wh;
            if (v > 1)
                tripSeconds += dt;
            topSpeed = Math.max(topSpeed, v);
            peakKw = Math.max(peakKw, powerKw);
            SprintTimer.update(now, v, d.isForwardDirection);

            // Save the odometer only when it moved enough, to spare the SD card
            if (!demo) {
                unsavedKm += km;
                if (unsavedKm > 0.5 || (v < 0.5 && unsavedKm > 0.01)) {
                    store.odoKm += unsavedKm;
                    unsavedKm = 0;
                }
            }
        }
        lastMs = now;
    }
    property real unsavedKm: 0

    Connections {
        target: UsbDashReceiver

        function onDashDataChanged() {
            if (!root.demo)
                root.step();
        }

        function onConnectionStatusChanged() {
            if (UsbDashReceiver.isConnected)
                root.demo = false;
        }
    }

    // Demo drive (Settings app, only without a VCU)
    onDemoChanged: {
        resetTrip();
        SprintTimer.reset();
        lastMs = 0;
        demoDrive.restart();
        demoData = demo ? demoDrive.next() : null;
    }

    Timer {
        interval: 50
        running: root.demo
        repeat: true
        onTriggered: {
            root.demoData = demoDrive.next();
            root.step();
        }
    }

    DemoDrive {
        id: demoDrive
    }
}
