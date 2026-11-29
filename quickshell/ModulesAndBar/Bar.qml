import QtQuick
import Quickshell
import "../Components"

PanelWindow {
    anchors {
        top: true
        right: true
        left: true
    }

    implicitHeight: 30
    color: "transparent"

    Text {
        anchors.centerIn: parent
        text: "Hello!"
        color: "White"
        font.pixelSize: 20
    }

    Row {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.rightMargin: 15

        BatteryPill {}
    }
}