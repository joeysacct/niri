import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls


PanelWindow {
    id: root
    anchors.top: true
    anchors.left: true
    anchors.right: true
    implicitHeight: 26

//    property color bg: "#1a1b26"
//    property color fg: "#a9b1d6"
    property color fg: "#272822"
    property color bg: "#c5bfa8"
    property int fontSize: 14
    property var workspaces: []

    Rectangle {
        anchors.fill: parent
        color: root.bg

        //left rectangle
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 8
            spacing: 4
            Row {
                spacing: 3
                Repeater {
                    model: workspaces

                    delegate: Rectangle {
                        width: 22
                        height: 26

                        color: modelData.is_active ? root.fg : root.bg

                        Text {
                            anchors.centerIn: parent
                            color: modelData.is_active? root.bg : root.fg
                            text: modelData.idx
                        }
                    }
                }

                Process {
                    id: getworkspaces
                    command: ['niri','msg','--json','workspaces']

                    stdout: SplitParser {
                        onRead: data => {
                            workspaces = JSON.parse(data).sort((a,b) => a.idx - b.idx)
                        }
                    } 
                }

                Timer {
                    interval: 250
                    running: true
                    repeat: true
                    onTriggered: getworkspaces.running = true
                }
            }

        }
        //middle rectangle
        Row {
            anchors.centerIn: parent
            spacing: 4

            Text{
                id: workitem
                color: root.fg
                font.pixelSize: root.fontSize
                anchors.centerIn: parent

                Process {
                    id: getworkitem
                    command: ['niri','msg','--json','focused-window']
                    running: true 

                    stdout: StdioCollector {
                        onStreamFinished: {
                            //set workspace txt
                            let obj = JSON.parse(this.text)
                            workitem.text = obj.title ? obj.title : ""
                        }
                    } 
                }

                Timer {
                    interval: 250
                    running: true
                    repeat: true
                    onTriggered: getworkitem.running = true
                }
            }
            
        }
        //right rectangle
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 8
            spacing: 4
            
            Text {
                id: battery
                color: root.fg
                font.pixelSize: root.fontSize
                horizontalAlignment: Text.AlignRight

                Process {
                    id: getbat
                    command: ['sh','-c','upower -i /org/freedesktop/UPower/devices/battery_BAT0']
                    running: true

                    stdout: StdioCollector {
                        onStreamFinished: {
                            const match = this.text.match(/percentage:\s*(\S+)/)
                            if (match)
                                battery.text = match[1]
                        }
                    } 
                }

                Timer {
                    interval: 600 // ms
                    running: true
                    repeat: true
                    onTriggered: getbat.running = true
                }
            }

            Text {
                id: separator
                text: "|"
                horizontalAlignment: Text.AlignRight
                font.pixelSize: root.fontSize
                color: root.fg
            }
            
                    
            Text{
                id: clock
                color: root.fg
                font.pixelSize: root.fontSize
                horizontalAlignment: Text.AlignRight

                Process {
                    id: getdate
                    command: ['date','+%H:%M %B %d']
                    running: true

                    stdout: StdioCollector {
                        onStreamFinished: clock.text = this.text
                    }
                }

                Timer {
                    interval: 1000 // ms
                    running: true
                    repeat: true
                    onTriggered: getdate.running = true

                }
            }

            Button {
                id: logout
                icon.color: root.fg
                text: "⏻"

                background: Rectangle {
                    color: root.bg
                    radius: 8
                }

                onClicked: {
                    Quickshell.execDetached(["niri","msg","action","quit"])
                }
            
            }
        }
    }
}
