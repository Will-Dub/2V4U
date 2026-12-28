import QtQuick
import Dashboard

// Fake 40 second drive, with the same fields as DashData
QtObject {
    id: sim

    property real t: 0
    property real v: 0
    property real motorT: 31
    property real fetT: 28

    function restart() {
        t = 0;
        v = 0;
    }

    // One step of 50 ms
    function next() {
        t += 0.05;
        const c = t % 40;
        let throttle = 0, brake = false, forward = true, state = "DRIVE";
        if (t < 1.5)
            state = "STANDBY";
        else if (t < 3)
            state = "PRECHARGE";
        else if (c < 4)
            throttle = 0;
        else if (c < 11)
            throttle = 1;
        else if (c < 24)
            throttle = 0.42 + 0.3 * Math.sin(c * 0.9);
        else if (c < 29) {
            throttle = 0;
            brake = true;
        } else if (c < 32)
            throttle = 0;
        else if (c < 36) {
            forward = false;
            throttle = 0.3;
        } else
            throttle = 0;

        const force = throttle * 3.4 * Math.max(0, 1 - v / 41);
        const drag = v > 0.1 ? 0.25 + v * 0.012 : 0;
        const a = force - drag - (brake ? 2.6 : 0);
        v = Math.max(0, v + a * 0.05 * 3.6);

        const amps = throttle * 95 * Math.max(0.15, 1 - v / 60) - (brake && v > 3 ? 28 : 0);
        const kw = amps * Math.min(1, 0.12 + v / 45) * 0.05;
        const volts = 52.6 - Math.max(0, kw) * 0.35;
        motorT += (31 + Math.abs(amps) * 0.35 - motorT) * 0.002;
        fetT += (28 + Math.abs(amps) * 0.25 - fetT) * 0.003;
        const rpm = v * 1000 / 60 / (Math.PI * Kart.wheelDiameterM) * Kart.gearRatio * Kart.polePairs;

        const cells = [], low = [], high = [];
        for (let i = 0; i < 16; i++) {
            const cell = volts / 16 + 0.004 * Math.sin(i * 2.3);
            cells.push(cell);
            low.push(cell - 0.035 - 0.01 * Math.abs(Math.sin(i)));
            high.push(cell + 0.02);
        }
        return {
            tickMs: Math.round(t * 1000),
            stateStr: state,
            vcuFaultFlags: 0,
            activeFaults: [],
            rpm: Math.round(forward ? rpm : -rpm),
            motorTemp: motorT,
            mosfetTemp: fetT,
            motorCurrent: amps,
            inputCurrent: kw * 1000 / volts,
            inputVoltage: volts,
            canRxCount: Math.round(t * 100),
            canTxCount: Math.round(t * 50),
            canTxFailCount: 0,
            accelX: a / 9.81,
            accelY: v > 5 ? 0.45 * Math.sin(t * 0.7) * v / 40 : 0,
            accelZ: 1,
            throttlePercent: Math.round(throttle * 100),
            targetAmp: throttle * 100,
            isKeyOn: true,
            isBrakePressed: brake,
            isStartPressed: false,
            isEStopPressed: false,
            isForwardDirection: forward,
            isThrottleValid: true,
            isMotorEnabled: state === "DRIVE",
            isPrechargeOn: state === "PRECHARGE",
            isContactorOn: state === "DRIVE",
            isBmsOk: true,
            bmsVoltage: volts,
            bmsCurrent: -kw * 1000 / volts,
            bmsSocPercent: Math.max(5, Math.round(82 - t / 60)),
            bmsProtectionFlags: 0,
            bmsFetStatus: 3,
            cellVoltages: cells,
            cellLowestVoltages: low,
            cellHighestVoltages: high,
            packTemperatures: [24.6, 23.1, 23.4],
            bmsProtectionCounts: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
        };
    }
}
