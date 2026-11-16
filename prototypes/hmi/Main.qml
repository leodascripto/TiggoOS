import QtQuick
import QtQuick.Window

// TiggoOS HMI mock. All vehicle values are simulated.
Window {
    id: root
    required property int designWidth
    required property int designHeight
    required property bool hasCluster
    required property real uiScale

    width: designWidth * uiScale
    height: designHeight * uiScale
    visible: true
    color: "#05070a"
    title: "TiggoOS HMI prototype"

    readonly property color fg: "#e8edf2"
    readonly property color dim: "#7d8894"
    readonly property color card: "#11161d"
    readonly property color accent: "#3fa7ff"

    // Simulated vehicle state
    QtObject {
        id: car
        property real speed: 0
        property real target: 62
        property int gear: 4
        property real fuel: 0.68
        property real outside: 27
        property real cabin: 22
    }
    Timer {
        interval: 50; running: true; repeat: true
        onTriggered: {
            car.speed += (car.target - car.speed) * 0.04
            if (Math.abs(car.target - car.speed) < 1) car.target = 30 + Math.random() * 80
        }
    }

    // Fixed design canvas, scaled to the window
    Item {
        id: canvas
        width: root.designWidth
        height: root.designHeight
        transformOrigin: Item.TopLeft
        scale: Math.min(root.width / width, root.height / height)

        Row {
            anchors.fill: parent

            // Cluster (20.5" profile only)
            Rectangle {
                visible: root.hasCluster
                width: visible ? 1920 : 0
                height: parent.height
                color: "#030405"

                Text {
                    anchors.centerIn: parent
                    text: Math.round(car.speed)
                    color: root.fg
                    font.pixelSize: 260; font.weight: Font.Light
                }
                Text {
                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.verticalCenter; topMargin: 140 }
                    text: "km/h"
                    color: root.dim; font.pixelSize: 40
                }
                Text {
                    anchors { left: parent.left; leftMargin: 120; verticalCenter: parent.verticalCenter }
                    text: "D" + car.gear
                    color: root.accent; font.pixelSize: 96; font.bold: true
                }
                Column {
                    anchors { right: parent.right; rightMargin: 120; verticalCenter: parent.verticalCenter }
                    spacing: 16
                    Text { text: "FUEL"; color: root.dim; font.pixelSize: 28 }
                    Rectangle {
                        width: 300; height: 16; radius: 8; color: root.card
                        Rectangle { width: parent.width * car.fuel; height: parent.height; radius: 8; color: root.accent }
                    }
                }
                Text {
                    anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter; bottomMargin: 30 }
                    text: "CLUSTER MOCK - not for road use"
                    color: "#4a525c"; font.pixelSize: 22
                }
            }

            // Infotainment
            Item {
                width: 1920
                height: parent.height

                // Status bar
                Item {
                    id: status
                    width: parent.width; height: 80
                    Text {
                        id: clock
                        anchors { left: parent.left; leftMargin: 48; verticalCenter: parent.verticalCenter }
                        color: root.fg; font.pixelSize: 38
                        function tick() { text = Qt.formatTime(new Date(), "hh:mm") }
                        Component.onCompleted: tick()
                        Timer { interval: 1000; running: true; repeat: true; onTriggered: clock.tick() }
                    }
                    Text {
                        anchors { right: parent.right; rightMargin: 48; verticalCenter: parent.verticalCenter }
                        text: Math.round(car.outside) + " C outside   |   TiggoOS 0.0.1"
                        color: root.dim; font.pixelSize: 28
                    }
                }

                // App cards
                Row {
                    anchors { top: status.bottom; left: parent.left; right: parent.right; bottom: dock.top; margins: 32 }
                    spacing: 32

                    component Card: Rectangle {
                        property string label
                        property string value
                        property string detail
                        width: (parent.width - 64) / 3
                        height: parent.height
                        radius: 28
                        color: area.pressed ? "#1a222c" : root.card
                        Column {
                            anchors { left: parent.left; top: parent.top; margins: 40 }
                            spacing: 18
                            Text { text: label; color: root.dim; font.pixelSize: 30 }
                            Text { text: value; color: root.fg; font.pixelSize: 64; font.weight: Font.DemiBold }
                            Text { text: detail; color: root.dim; font.pixelSize: 28; width: 500; wrapMode: Text.WordWrap }
                        }
                        MouseArea { id: area; anchors.fill: parent }
                    }

                    Card { label: "MEDIA"; value: "Radio FM 98.5"; detail: "Bluetooth audio, USB, FM (mock)" }
                    Card { label: "NAVIGATION"; value: "Sao Paulo"; detail: "Map engine TBD (open source candidates: Qt Location, MapLibre)" }
                    Card {
                        label: "CLIMATE"; value: Math.round(car.cabin) + " C"
                        detail: "Read-only mock. Real values would come from the vehicle MCU, never written by this prototype."
                    }
                }

                // Dock
                Row {
                    id: dock
                    anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter; bottomMargin: 24 }
                    spacing: 24
                    Repeater {
                        model: ["Home", "Media", "Phone", "Maps", "Car", "Settings"]
                        Rectangle {
                            required property string modelData
                            required property int index
                            width: 220; height: 84; radius: 42
                            color: index === 0 ? root.accent : root.card
                            Text {
                                anchors.centerIn: parent
                                text: modelData
                                color: index === 0 ? "#00121f" : root.fg
                                font.pixelSize: 30
                            }
                        }
                    }
                }
            }
        }
    }
}
