pragma Singleton

import QtQuick

QtObject {
    // Accent, changed from the Settings app
    property color accent: "#FF6A13"

    // Surfaces
    readonly property color bg: "#08090A"
    readonly property color panel: "#141618"
    readonly property color panelHi: "#202326"
    readonly property color line: "#2C3034"

    // Text
    readonly property color text: "#FFFFFF"
    readonly property color dim: "#A8ADB3"
    readonly property color faint: "#6B7178"

    // Meaning (same everywhere)
    readonly property color regen: "#35C6F4"
    readonly property color ok: "#4CD964"
    readonly property color warn: "#FFB400"
    readonly property color alert: "#FF3030"

    // Fonts (all the digits have the same width, so numbers do not shake)
    readonly property string fontMedium: medium.font.family
    readonly property string fontBold: bold.font.family
    readonly property string fontBlack: black.font.family

    readonly property FontLoader medium: FontLoader {
        source: "qrc:/assets/fonts/KartSans-Medium.ttf"
    }
    readonly property FontLoader bold: FontLoader {
        source: "qrc:/assets/fonts/KartSans-Bold.ttf"
    }
    readonly property FontLoader black: FontLoader {
        source: "qrc:/assets/fonts/KartSans-Black.ttf"
    }

    // Normal -> warning -> alert
    function level(value, warnAt, alertAt) {
        if (value >= alertAt)
            return alert;
        if (value >= warnAt)
            return warn;
        return text;
    }

    // Color of a battery charge in %
    function charge(percent) {
        if (percent <= 10)
            return alert;
        if (percent <= 20)
            return warn;
        return accent;
    }
}
