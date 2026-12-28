import QtQuick
import QtQuick.Layouts
import Dashboard

// Big number, without the empty space above and below the digits
Txt {
    height: font.pixelSize
    Layout.preferredHeight: font.pixelSize
    verticalAlignment: Text.AlignVCenter
    font.family: AppTheme.fontBlack
}
