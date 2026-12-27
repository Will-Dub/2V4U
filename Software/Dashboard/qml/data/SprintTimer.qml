pragma Singleton

import QtQuick
import QtCore

// Times the kart from a stop to the target speed
Item {
    id: root

    property alias target: store.target
    property string state: "stop"       // "stop" -> "ready" -> "run" -> "done"
    property real time: 0               // seconds
    property var trace: []              // [{t, v}] of the last run
    property bool isRecord: false

    readonly property real best: {
        const seconds = JSON.parse(store.records)[target];
        return seconds === undefined ? NaN : seconds;
    }

    // Last moment the kart was stopped, and last message
    property real standingMs: 0
    property real startMs: 0
    property real lastMs: 0
    property real lastSpeed: 0

    Settings {
        id: store
        category: "sprint"
        property int target: 30
        property string records: "{}"
    }

    onTargetChanged: reset()

    function reset() {
        state = "stop";
        time = 0;
        trace = [];
        isRecord = false;
        standingMs = 0;
    }

    function clearRecords() {
        store.records = "{}";
    }

    function saveRecord() {
        const records = JSON.parse(store.records);
        records[target] = time;
        store.records = JSON.stringify(records);
    }

    // Called for every VCU message
    function update(nowMs, speed, isForward) {
        if (state === "run")
            run(nowMs, speed);
        else if (speed < 0.5)
            wait(nowMs);
        else if (isForward && standingMs > 0 && nowMs - standingMs < 500)
            start();

        lastMs = nowMs;
        lastSpeed = speed;
    }

    function wait(nowMs) {
        standingMs = nowMs;
        if (state !== "done")
            state = "ready";
    }

    function start() {
        startMs = standingMs;
        trace = [
            {
                "t": 0,
                "v": 0
            }
        ];
        isRecord = false;
        state = "run";
    }

    function run(nowMs, speed) {
        time = (nowMs - startMs) / 1000;
        trace = trace.concat([
            {
                "t": time,
                "v": speed
            }
        ]);

        if (speed >= target)
            finish(nowMs, speed);
        else if (speed < 0.5 || time > 60)
            state = "stop";
    }

    function finish(nowMs, speed) {
        // Find the exact moment between the last two messages
        const part = (target - lastSpeed) / Math.max(speed - lastSpeed, 0.001);
        time = (lastMs + part * (nowMs - lastMs) - startMs) / 1000;

        isRecord = !Kart.demo && (isNaN(best) || time < best);
        if (isRecord)
            saveRecord();
        state = "done";
    }
}
