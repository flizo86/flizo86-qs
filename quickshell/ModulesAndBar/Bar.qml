import QtQuick
import Quickshell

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
}