import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Networking
import Quickshell.Bluetooth
import QtQuick.Controls

ShellRoot {
    // ========================================================
    // 🕒 CENTER PANEL WINDOW: Dynamic Time & Battery Notch
    // ========================================================
    Variants {
        model: Quickshell.screens
        
        delegate: PanelWindow {
            id: barWindow
            screen: modelData
            
            anchors.top: true
            width: 420
            implicitHeight: visualNotch.height + 12
            color: "transparent"

            mask: Region { item: visualNotch }

            Rectangle {
                id: visualNotch
                
                width: hoverTrigger.containsMouse ? 400 : 180
                height: hoverTrigger.containsMouse ? 180 : 28
                
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 6 
                
                color: "#1d2021" 
                radius: hoverTrigger.containsMouse ? 12 : 6
                border.color: hoverTrigger.containsMouse ? "#fe8019" : "#3c3836" 
                border.width: 1
                clip: true 

                Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                MouseArea {
                    id: hoverTrigger
                    anchors.fill: parent
                    hoverEnabled: true
                }

                // --- STATE 1: COLLAPSED VIEW ---
                Row {
                    anchors.centerIn: parent
                    opacity: hoverTrigger.containsMouse ? 0.0 : 1.0
                    visible: opacity > 0.0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                    
                    Text {
                        id: collapsedClock
                        color: "#ebdbb2"
                        font.pixelSize: 13
                        font.bold: true
                        font.family: "JetBrains Mono"
                        
                        function updateTime() {
                            collapsedClock.text = "🕒 " + new Date().toLocaleTimeString(Qt.locale("en_US"), "hh:mm AP")
                        }
                        Component.onCompleted: updateTime()
                    }
                    Timer { interval: 30000; running: true; repeat: true; onTriggered: collapsedClock.updateTime() }
                }

                // --- STATE 2: EXPANDED VIEW ---
                Column {
                    anchors.fill: parent
                    anchors.margins: 15
                    opacity: hoverTrigger.containsMouse ? 1.0 : 0.0
                    visible: opacity > 0.0
                    spacing: 12
                    
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                    
                    Text {
                        id: detailedClock
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: "#fe8019" 
                        font.pixelSize: 22
                        font.bold: true
                        font.family: "JetBrains Mono"
                        
                        function updateTime() {
                            detailedClock.text = new Date().toLocaleTimeString(Qt.locale("en_US"), "hh:mm:ss AP")
                        }
                        Component.onCompleted: updateTime()
                    }
                    Timer { interval: 1000; running: hoverTrigger.containsMouse; repeat: true; onTriggered: detailedClock.updateTime() }
                    
                    Rectangle { width: parent.width; height: 1; color: "#3c3836" }
                    
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 40
                        
                        Text {
                            text: {
                                if (!UPower.primaryDevice) return "🔋 --%"
                                var pct = Math.round(UPower.primaryDevice.percentage)
                                var charging = UPower.primaryDevice.state === UPowerDevice.State.Charging
                                return (charging ? "⚡ " : "🔋 ") + pct + "%"
                            }
                            color: (UPower.primaryDevice && UPower.primaryDevice.state === UPowerDevice.State.Charging) ? "#b8bb26" : "#ebdbb2"
                            font.pixelSize: 13
                            font.bold: true
                        }
                        
                        Text {
                            text: "WORKSPACE: 主"
                            color: "#8ec07c" 
                            font.pixelSize: 13
                            font.bold: true
                        }
                    }
                    
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "🎵 Player Status: Idle"
                        color: "#a89984"
                        font.pixelSize: 12
                        font.italic: true
                    }
                }
            }
        }
    }

    // ========================================================
    // 🎛️ RIGHT PANEL WINDOW: Expandable Custom Hardware Tray
    // ========================================================
    Variants {
        model: Quickshell.screens
        
        delegate: PanelWindow {
            id: rightSysTrayWindow
            screen: modelData
            
            anchors.top: true
            anchors.right: true
            
            implicitWidth: sysTrayLayoutRow.width + 30
            implicitHeight: 44
            color: "transparent"
            
            mask: Region { item: sysTrayLayoutRow }
            
            Row {
                id: sysTrayLayoutRow
                anchors.right: parent.right
                anchors.rightMargin: 15
                anchors.top: parent.top
                anchors.topMargin: 8
                spacing: 10
                
                PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

                // 🌐 PILL A: Expandable WiFi Connection
                Rectangle {
                    id: wifiPill
                    width: wifiHover.containsMouse ? 140 : 36
                    height: 28
                    radius: 14
                    color: "#282828"
                    border.color: wifiHover.containsMouse ? "#fe8019" : "#3c3836"
                    clip: true
                    Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    
                    MouseArea { id: wifiHover; anchors.fill: parent; hoverEnabled: true }
                    
                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: "🌐"; font.pixelSize: 12 }
                        Text {
                            text: Networking.activeConnectionName ? Networking.activeConnectionName : "Disconnected"
                            color: "#ebdbb2"; font.pixelSize: 11; font.bold: true
                            visible: wifiHover.containsMouse
                        }
                    }
                }

                // 🔵 PILL B: Expandable Bluetooth Connected Devices
                Rectangle {
                    id: btPill
                    width: btHover.containsMouse ? 140 : 36
                    height: 28
                    radius: 14
                    color: "#282828"
                    border.color: btHover.containsMouse ? "#fe8019" : "#3c3836"
                    clip: true
                    Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    
                    MouseArea { id: btHover; anchors.fill: parent; hoverEnabled: true }
                    
                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: "🔵"; font.pixelSize: 12 }
                        Text {
                            text: Bluetooth.connectedDevicesCount > 0 ? Bluetooth.firstConnectedDeviceName : "No Devices"
                            color: "#ebdbb2"; font.pixelSize: 11; font.bold: true
                            visible: btHover.containsMouse
                        }
                    }
                }

                // 🔊 PILL C: Expandable Volume Slider Engine
                Rectangle {
                    id: volPill
                    width: volHover.containsMouse ? 160 : 36
                    height: 28
                    radius: 14
                    color: "#282828"
                    border.color: volHover.containsMouse ? "#fe8019" : "#3c3836"
                    clip: true
                    Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    
                    MouseArea { id: volHover; anchors.fill: parent; hoverEnabled: true }
                    
                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8
                        
                        Text {
                            text: {
                                var sink = Pipewire.defaultAudioSink
                                if (!sink || !sink.audio) return "🔊"
                                return sink.audio.muted ? "🔇" : "🔊"
                            }
                            font.pixelSize: 12
                        }
                        
                        Slider {
                            id: volumeSlider
                            width: 110
                            visible: volHover.containsMouse
                            anchors.verticalCenter: parent.verticalCenter
                            from: 0.0
                            to: 1.0
                            value: (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio) ? Pipewire.defaultAudioSink.audio.volume : 0.0
                            
                            onMoved: {
                                var sink = Pipewire.defaultAudioSink
                                if (sink && sink.audio) {
                                    sink.audio.volume = value
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
