import QtQuick
import QtQuick.Window
import QtQuick.Shapes

// TiggoOS HMI prototype. Vehicle signals are SIMULATED, limited to the ones the
// factory head unit is known to receive (see research/drivers/vehicle-bus.md):
// speed, gear (P/R/N/D), parking brake, day/night.
Window {
    id: root
    required property int designWidth
    required property int designHeight
    required property bool hasCluster
    required property real uiScale
    property string startScreen: "home"
    property string startTheme: "auto"
    property bool simulate: true

    width: designWidth * uiScale
    height: designHeight * uiScale
    visible: true
    title: "TiggoOS HMI prototype"
    color: t.bg

    // ---------- Theme ----------
    property string themeMode: startTheme            // auto | day | night
    readonly property bool night: themeMode === "night" || (themeMode === "auto" && car.nightSensor)
    QtObject {
        id: t
        readonly property color bg:      root.night ? "#07090c" : "#eef1f5"
        readonly property color surface: root.night ? "#10151c" : "#ffffff"
        readonly property color raised:  root.night ? "#18202a" : "#e3e8ee"
        readonly property color fg:      root.night ? "#e9eef3" : "#111821"
        readonly property color dim:     root.night ? "#8a95a1" : "#5b6673"
        readonly property color line:    root.night ? "#222b36" : "#d5dbe2"
        readonly property color accent:  "#2f9bff"
        readonly property color accentInk: "#00121f"
        readonly property color warn:    "#ff9f2f"
        readonly property int radius: 28
    }

    // ---------- Simulated vehicle (AA sensor ids in comments) ----------
    QtObject {
        id: car
        property real speed: 0            // id 2, km/h
        property string gear: "P"         // id 7
        property bool parkingBrake: true  // id 6
        property bool nightSensor: false  // id 9
        property real target: 0
        property real fuel: 0.64          // not exposed via AA; mock only
        property real outside: 27
        property int phase: 0
    }
    // Drive cycle: P -> D (accelerate, cruise, slow down) -> R (reverse) -> P
    Timer {
        interval: 4000; running: root.simulate; repeat: true; triggeredOnStart: true
        onTriggered: {
            car.phase = (car.phase + 1) % 8
            switch (car.phase) {
            case 1: car.parkingBrake = false; car.gear = "D"; car.target = 45; break
            case 2: car.target = 72; break
            case 3: car.target = 60; break
            case 4: car.target = 0; break
            case 5: car.gear = "R"; car.target = 6; break
            case 6: car.target = 0; break
            case 7: car.gear = "P"; car.parkingBrake = true; car.nightSensor = !car.nightSensor; break
            }
        }
    }
    Timer {
        interval: 50; running: root.simulate; repeat: true
        onTriggered: car.speed += (car.target - car.speed) * 0.05
    }

    // ---------- Icons (24x24 paths, Material Icons, Apache-2.0) ----------
    readonly property var icons: ({
        home: "M10 20v-6h4v6h5v-8h3L12 3 2 12h3v8z",
        media: "M12 3v10.55c-.59-.34-1.27-.55-2-.55-2.21 0-4 1.79-4 4s1.79 4 4 4 4-1.79 4-4V7h4V3h-6z",
        phone: "M6.62 10.79c1.44 2.83 3.76 5.14 6.59 6.59l2.2-2.2c.27-.27.67-.36 1.02-.24 1.12.37 2.33.57 3.57.57.55 0 1 .45 1 1V20c0 .55-.45 1-1 1-9.39 0-17-7.61-17-17 0-.55.45-1 1-1h3.5c.55 0 1 .45 1 1 0 1.25.2 2.45.57 3.57.11.35.03.74-.25 1.02l-2.2 2.2z",
        maps: "M12 2L4.5 20.29l.71.71L12 18l6.79 3 .71-.71z",
        car: "M18.92 6.01C18.72 5.42 18.16 5 17.5 5h-11c-.66 0-1.21.42-1.42 1.01L3 12v8c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-1h12v1c0 .55.45 1 1 1h1c.55 0 1-.45 1-1v-8l-2.08-5.99zM6.5 16c-.83 0-1.5-.67-1.5-1.5S5.67 13 6.5 13s1.5.67 1.5 1.5S7.33 16 6.5 16zm11 0c-.83 0-1.5-.67-1.5-1.5s.67-1.5 1.5-1.5 1.5.67 1.5 1.5-.67 1.5-1.5 1.5zM5 11l1.5-4.5h11L19 11H5z",
        settings: "M3 17v2h6v-2H3zM3 5v2h10V5H3zm10 16v-2h8v-2h-8v-2h-2v6h2zM7 9v2H3v2h4v2h2V9H7zm14 4v-2H11v2h10zm-6-4h2V7h4V5h-4V3h-2v6z",
        play: "M8 5v14l11-7z",
        pause: "M6 19h4V5H6v14zm8-14v14h4V5h-4z",
        next: "M6 18l8.5-6L6 6v12zM16 6v12h2V6h-2z",
        prev: "M6 6h2v12H6zm3.5 6l8.5 6V6z",
        bt: "M17.71 7.71L12 2h-1v7.59L6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 11 14.41V22h1l5.71-5.71-4.3-4.29 4.3-4.29zM13 5.83l1.88 1.88L13 9.59V5.83zm1.88 10.46L13 18.17v-3.76l1.88 1.88z",
        wifi: "M1 9l2 2c4.97-4.97 13.03-4.97 18 0l2-2C16.93 2.93 7.08 2.93 1 9zm8 8l3 3 3-3c-1.65-1.66-4.34-1.66-6 0zm-4-4l2 2c2.76-2.76 7.24-2.76 10 0l2-2C15.14 9.14 8.87 9.14 5 13z",
        fuel: "M19.77 7.23l.01-.01-3.72-3.72L15 4.56l2.11 2.11c-.94.36-1.61 1.26-1.61 2.33 0 1.38 1.12 2.5 2.5 2.5.36 0 .69-.08 1-.21v7.21c0 .55-.45 1-1 1s-1-.45-1-1V14c0-1.1-.9-2-2-2h-1V5c0-1.1-.9-2-2-2H6c-1.1 0-2 .9-2 2v16h10v-7.5h1.5v5c0 1.38 1.12 2.5 2.5 2.5s2.5-1.12 2.5-2.5V9c0-.69-.28-1.32-.73-1.77zM12 10H6V5h6v5z",
        camera: "M17 10.5V7c0-.55-.45-1-1-1H4c-.55 0-1 .45-1 1v10c0 .55.45 1 1 1h12c.55 0 1-.45 1-1v-3.5l4 4v-11l-4 4z",
        mic: "M12 14c1.66 0 2.99-1.34 2.99-3L15 5c0-1.66-1.34-3-3-3S9 3.34 9 5v6c0 1.66 1.34 3 3 3zm5.3-3c0 3-2.54 5.1-5.3 5.1S6.7 14 6.7 11H5c0 3.41 2.72 6.23 6 6.72V21h2v-3.28c3.28-.48 6-3.3 6-6.72h-1.7z"
    })

    component Icon: Item {
        id: ic
        property string name
        property color color: t.fg
        property real size: 48
        width: size; height: size
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            scale: ic.size / 24
            transformOrigin: Item.TopLeft
            ShapePath {
                fillColor: ic.color
                strokeColor: "transparent"
                PathSvg { path: root.icons[ic.name] || "" }
            }
        }
    }

    component Card: Rectangle {
        radius: t.radius
        color: t.surface
        border.color: t.line
        border.width: root.night ? 0 : 1
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    component Label: Text {
        color: t.fg
        font.pixelSize: 30
        Behavior on color { ColorAnimation { duration: 400 } }
    }

    component RoundButton: Rectangle {
        id: rb
        property string icon
        property bool primary: false
        signal clicked()
        width: 96; height: 96; radius: 48
        color: primary ? t.accent : (ma.pressed ? t.line : t.raised)
        Icon { anchors.centerIn: parent; name: rb.icon; size: 48; color: rb.primary ? t.accentInk : t.fg }
        MouseArea { id: ma; anchors.fill: parent; onClicked: rb.clicked() }
    }

    // ---------- Media state (mock) ----------
    QtObject {
        id: media
        property var tracks: [
            { title: "Estrada Livre", artist: "Demo Artist", len: 214 },
            { title: "Noite na Serra", artist: "Demo Artist", len: 187 },
            { title: "Tiggo Groove", artist: "Demo Band", len: 241 }
        ]
        property int index: 0
        property bool playing: true
        property real pos: 63
        readonly property var current: tracks[index]
        function next() { index = (index + 1) % tracks.length; pos = 0 }
        function prev() { index = (index + tracks.length - 1) % tracks.length; pos = 0 }
    }
    Timer {
        interval: 1000; running: media.playing; repeat: true
        onTriggered: { media.pos += 1; if (media.pos >= media.current.len) media.next() }
    }
    function mmss(s) { s = Math.floor(s); return Math.floor(s / 60) + ":" + ("0" + s % 60).slice(-2) }

    // ---------- Canvas (fixed design size, scaled to window) ----------
    Item {
        id: canvas
        width: root.designWidth
        height: root.designHeight
        transformOrigin: Item.TopLeft
        scale: Math.min(root.width / width, root.height / height)

        Row {
            anchors.fill: parent

            // ----- Cluster (20.5in profile only) -----
            Rectangle {
                visible: root.hasCluster
                width: visible ? 1920 : 0
                height: parent.height
                color: root.night ? "#030405" : "#dfe4ea"

                Shape {
                    id: gauge
                    anchors.centerIn: parent
                    width: 520; height: 520
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: t.line; strokeWidth: 18; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                        PathAngleArc { centerX: 260; centerY: 260; radiusX: 240; radiusY: 240; startAngle: 135; sweepAngle: 270 }
                    }
                    ShapePath {
                        strokeColor: t.accent; strokeWidth: 18; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                        PathAngleArc { centerX: 260; centerY: 260; radiusX: 240; radiusY: 240; startAngle: 135; sweepAngle: 270 * Math.min(car.speed / 160, 1) }
                    }
                }
                Label { anchors.centerIn: gauge; text: Math.round(car.speed); font.pixelSize: 180; font.weight: Font.Light }
                Label { anchors { horizontalCenter: gauge.horizontalCenter; top: gauge.verticalCenter; topMargin: 110 }
                    text: "km/h"; color: t.dim; font.pixelSize: 36 }

                Row {
                    anchors { left: parent.left; leftMargin: 140; verticalCenter: parent.verticalCenter }
                    spacing: 28
                    Repeater {
                        model: ["P", "R", "N", "D"]
                        Label {
                            required property string modelData
                            text: modelData
                            font.pixelSize: modelData === car.gear ? 96 : 56
                            font.bold: modelData === car.gear
                            color: modelData === car.gear ? t.accent : t.dim
                            anchors.bottom: parent.bottom
                        }
                    }
                }
                Column {
                    anchors { right: parent.right; rightMargin: 140; verticalCenter: parent.verticalCenter }
                    spacing: 18
                    Row {
                        spacing: 14
                        Icon { name: "fuel"; size: 40; color: t.dim }
                        Label { text: Math.round(car.fuel * 100) + "%"; color: t.dim; font.pixelSize: 32 }
                    }
                    Rectangle {
                        width: 320; height: 14; radius: 7; color: t.line
                        Rectangle { width: parent.width * car.fuel; height: parent.height; radius: 7; color: t.accent }
                    }
                    Label { visible: car.parkingBrake; text: "(P) Parking brake"; color: t.warn; font.pixelSize: 30 }
                }
                Label {
                    anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter; bottomMargin: 26 }
                    text: "Cluster mock. Simulated data, not for road use."
                    color: t.dim; font.pixelSize: 22; opacity: 0.6
                }
            }

            // ----- Infotainment 1920x720 -----
            Item {
                id: hu
                width: 1920
                height: parent.height
                property string screen: root.startScreen

                // Side dock: 120 px, same width the factory unit reserves next to Android Auto
                Rectangle {
                    id: dock
                    width: 120; height: parent.height
                    color: t.surface
                    Behavior on color { ColorAnimation { duration: 400 } }
                    Column {
                        anchors.centerIn: parent
                        spacing: 22
                        Repeater {
                            model: ["home", "media", "phone", "maps", "car", "settings"]
                            Rectangle {
                                required property string modelData
                                width: 84; height: 84; radius: 26
                                color: hu.screen === modelData ? t.accent : (dm.pressed ? t.raised : "transparent")
                                Behavior on color { ColorAnimation { duration: 180 } }
                                Icon {
                                    anchors.centerIn: parent; name: modelData; size: 44
                                    color: hu.screen === modelData ? t.accentInk : t.dim
                                }
                                MouseArea { id: dm; anchors.fill: parent; onClicked: hu.screen = modelData }
                            }
                        }
                    }
                }

                // Status bar
                Item {
                    id: status
                    anchors { left: dock.right; right: parent.right; top: parent.top }
                    height: 84
                    Label {
                        id: clock
                        anchors { left: parent.left; leftMargin: 40; verticalCenter: parent.verticalCenter }
                        font.pixelSize: 36; font.weight: Font.DemiBold
                        function tick() { text = Qt.formatTime(new Date(), "hh:mm") }
                        Component.onCompleted: tick()
                        Timer { interval: 5000; running: true; repeat: true; onTriggered: clock.tick() }
                    }
                    Row {
                        anchors { right: parent.right; rightMargin: 40; verticalCenter: parent.verticalCenter }
                        spacing: 26
                        Label { text: Math.round(car.outside) + "°C"; color: t.dim; anchors.verticalCenter: parent.verticalCenter }
                        Icon { name: "bt"; size: 34; color: t.dim; anchors.verticalCenter: parent.verticalCenter }
                        Icon { name: "wifi"; size: 34; color: t.dim; anchors.verticalCenter: parent.verticalCenter }
                        Label { text: root.night ? "Night" : "Day"; color: t.dim; font.pixelSize: 26; anchors.verticalCenter: parent.verticalCenter }
                    }
                }

                // Screens
                Item {
                    id: content
                    anchors { left: dock.right; right: parent.right; top: status.bottom; bottom: parent.bottom; margins: 28; topMargin: 0 }

                    // ---- Home ----
                    Row {
                        id: homeScreen
                        anchors.fill: parent
                        spacing: 28
                        visible: opacity > 0
                        opacity: hu.screen === "home" ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 220 } }

                        Card {   // driving
                            width: 520; height: parent.height
                            Label { id: hs; anchors { left: parent.left; top: parent.top; margins: 40 }
                    text: "DRIVING"; color: t.dim; font.pixelSize: 26; font.letterSpacing: 2 }
                            Row {
                                anchors { left: parent.left; leftMargin: 40; top: hs.bottom; topMargin: 20 }
                                spacing: 16
                                Label { text: Math.round(car.speed); font.pixelSize: 150; font.weight: Font.Light }
                                Label { text: "km/h"; color: t.dim; font.pixelSize: 34; anchors.baseline: parent.children[0].baseline }
                            }
                            Row {
                                anchors { left: parent.left; bottom: parent.bottom; margins: 40 }
                                spacing: 18
                                Repeater {
                                    model: ["P", "R", "N", "D"]
                                    Rectangle {
                                        required property string modelData
                                        width: 84; height: 84; radius: 22
                                        color: modelData === car.gear ? t.accent : t.raised
                                        Label {
                                            anchors.centerIn: parent; text: modelData; font.pixelSize: 40; font.bold: true
                                            color: modelData === car.gear ? t.accentInk : t.dim
                                        }
                                    }
                                }
                            }
                            Label {
                                anchors { right: parent.right; top: parent.top; margins: 40 }
                                visible: car.parkingBrake; text: "(P) Brake"; color: t.warn; font.pixelSize: 26
                            }
                        }

                        Card {   // media
                            width: (parent.width - 520 - 56) / 2; height: parent.height
                            Label { id: mh; anchors { left: parent.left; top: parent.top; margins: 40 }
                    text: "NOW PLAYING"; color: t.dim; font.pixelSize: 26; font.letterSpacing: 2 }
                            Rectangle {
                                id: art
                                anchors { left: parent.left; leftMargin: 40; top: mh.bottom; topMargin: 26 }
                                width: 150; height: 150; radius: 24
                                gradient: Gradient {
                                    GradientStop { position: 0; color: "#2f9bff" }
                                    GradientStop { position: 1; color: "#7b4dff" }
                                }
                                Icon { anchors.centerIn: parent; name: "media"; size: 72; color: "#ffffff" }
                            }
                            Column {
                                anchors { left: art.right; leftMargin: 28; right: parent.right; rightMargin: 40; verticalCenter: art.verticalCenter }
                                spacing: 8
                                Label { text: media.current.title; font.pixelSize: 40; font.weight: Font.DemiBold; elide: Text.ElideRight; width: parent.width }
                                Label { text: media.current.artist; color: t.dim; font.pixelSize: 28 }
                            }
                            Rectangle {
                                id: bar
                                anchors { left: parent.left; right: parent.right; bottom: ctrls.top; margins: 40; bottomMargin: 28 }
                                height: 8; radius: 4; color: t.line
                                Rectangle { width: parent.width * media.pos / media.current.len; height: parent.height; radius: 4; color: t.accent }
                            }
                            Row {
                                id: ctrls
                                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 36 }
                                spacing: 36
                                RoundButton { icon: "prev"; onClicked: media.prev() }
                                RoundButton { icon: media.playing ? "pause" : "play"; primary: true; onClicked: media.playing = !media.playing }
                                RoundButton { icon: "next"; onClicked: media.next() }
                            }
                        }

                        Card {   // navigation placeholder
                            width: (parent.width - 520 - 56) / 2; height: parent.height
                            clip: true
                            Canvas {   // abstract map
                                anchors.fill: parent
                                property bool n: root.night
                                onNChanged: requestPaint()
                                onPaint: {
                                    var c = getContext("2d"); c.reset()
                                    c.strokeStyle = root.night ? "#1f2a36" : "#d9e0e8"; c.lineWidth = 14
                                    for (var i = 0; i < 6; i++) { c.beginPath(); c.moveTo(0, 60 + i * 110); c.lineTo(width, 20 + i * 120); c.stroke() }
                                    for (var j = 0; j < 5; j++) { c.beginPath(); c.moveTo(80 + j * 150, 0); c.lineTo(40 + j * 170, height); c.stroke() }
                                    c.strokeStyle = "#2f9bff"; c.lineWidth = 12; c.lineCap = "round"
                                    c.beginPath(); c.moveTo(width * 0.2, height * 0.9); c.lineTo(width * 0.45, height * 0.55); c.lineTo(width * 0.8, height * 0.3); c.stroke()
                                }
                            }
                            Rectangle {
                                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 24 }
                                height: 120; radius: 22; color: t.surface; opacity: 0.95
                                Icon { id: ni; anchors { left: parent.left; leftMargin: 26; verticalCenter: parent.verticalCenter }
                    name: "maps"; size: 56; color: t.accent }
                                Column {
                                    anchors { left: ni.right; leftMargin: 22; verticalCenter: parent.verticalCenter }
                                    Label { text: "Navigation via Android Auto"; font.pixelSize: 28; font.weight: Font.DemiBold }
                                    Label { text: "Native maps: to be decided"; color: t.dim; font.pixelSize: 22 }
                                }
                            }
                        }
                    }

                    // ---- Car ----
                    Card {
                        anchors.fill: parent
                        visible: opacity > 0
                        opacity: hu.screen === "car" ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 220 } }
                        Label { id: ch; anchors { left: parent.left; top: parent.top; margins: 40 }
                    text: "Vehicle signals"; font.pixelSize: 40; font.weight: Font.DemiBold }
                        Label { anchors { left: ch.right; leftMargin: 20; baseline: ch.baseline }
                    text: "signals the factory head unit receives (simulated values)"; color: t.dim; font.pixelSize: 24 }
                        Grid {
                            anchors { left: parent.left; right: parent.right; top: ch.bottom; margins: 40 }
                            columns: 3; columnSpacing: 24; rowSpacing: 24
                            Repeater {
                                model: [
                                    { k: "Speed", v: Math.round(car.speed) + " km/h", s: "AA sensor 2" },
                                    { k: "Gear", v: car.gear, s: "AA sensor 7" },
                                    { k: "Parking brake", v: car.parkingBrake ? "On" : "Off", s: "AA sensor 6" },
                                    { k: "Light", v: car.nightSensor ? "Night" : "Day", s: "AA sensor 9" },
                                    { k: "Driving restrictions", v: car.speed > 3 ? "Active" : "None", s: "AA sensor 11" },
                                    { k: "Sensors 10 / 17", v: "Unknown", s: "needs a driving capture" }
                                ]
                                Rectangle {
                                    required property var modelData
                                    width: (content.width - 80 - 48) / 3; height: 150; radius: 22; color: t.raised
                                    Column {
                                        anchors { left: parent.left; leftMargin: 28; verticalCenter: parent.verticalCenter }
                                        spacing: 6
                                        Label { text: modelData.k; color: t.dim; font.pixelSize: 24 }
                                        Label { text: modelData.v; font.pixelSize: 44; font.weight: Font.DemiBold }
                                        Label { text: modelData.s; color: t.dim; font.pixelSize: 20; opacity: 0.8 }
                                    }
                                }
                            }
                        }
                    }

                    // ---- Media ----
                    Card {
                        anchors.fill: parent
                        visible: opacity > 0
                        opacity: hu.screen === "media" ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 220 } }
                        Rectangle {
                            id: bigArt
                            anchors { left: parent.left; leftMargin: 48; verticalCenter: parent.verticalCenter }
                            width: 440; height: 440; radius: 36
                            gradient: Gradient {
                                GradientStop { position: 0; color: "#2f9bff" }
                                GradientStop { position: 1; color: "#7b4dff" }
                            }
                            Icon { anchors.centerIn: parent; name: "media"; size: 180; color: "#ffffff" }
                        }
                        Column {
                            anchors { left: bigArt.right; leftMargin: 56; right: parent.right; rightMargin: 56; verticalCenter: parent.verticalCenter }
                            spacing: 18
                            Label { text: "Bluetooth audio (mock)"; color: t.dim; font.pixelSize: 26 }
                            Label { text: media.current.title; font.pixelSize: 64; font.weight: Font.DemiBold }
                            Label { text: media.current.artist; color: t.dim; font.pixelSize: 34 }
                            Item { width: 1; height: 20 }
                            Rectangle {
                                width: parent.width; height: 10; radius: 5; color: t.line
                                Rectangle { width: parent.width * media.pos / media.current.len; height: parent.height; radius: 5; color: t.accent }
                            }
                            Item {
                                width: parent.width; height: 30
                                Label { text: root.mmss(media.pos); color: t.dim; font.pixelSize: 24 }
                                Label { anchors.right: parent.right; text: root.mmss(media.current.len); color: t.dim; font.pixelSize: 24 }
                            }
                            Row {
                                spacing: 40
                                RoundButton { icon: "prev"; onClicked: media.prev() }
                                RoundButton { icon: media.playing ? "pause" : "play"; primary: true; width: 120; height: 120; radius: 60; onClicked: media.playing = !media.playing }
                                RoundButton { icon: "next"; onClicked: media.next() }
                            }
                        }
                    }

                    // ---- Phone ----
                    Card {
                        anchors.fill: parent
                        visible: opacity > 0
                        opacity: hu.screen === "phone" ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 220 } }
                        Column {
                            anchors.centerIn: parent
                            spacing: 20
                            Icon { anchors.horizontalCenter: parent.horizontalCenter; name: "phone"; size: 120; color: t.dim }
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "No phone connected"; font.pixelSize: 44; font.weight: Font.DemiBold }
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Calls use Bluetooth HFP (call keys are not forwarded through Android Auto)"; color: t.dim; font.pixelSize: 26 }
                        }
                    }

                    // ---- Maps ----
                    Card {
                        anchors.fill: parent
                        visible: opacity > 0
                        opacity: hu.screen === "maps" ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 220 } }
                        Column {
                            anchors.centerIn: parent
                            spacing: 20
                            Icon { anchors.horizontalCenter: parent.horizontalCenter; name: "maps"; size: 120; color: t.accent }
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Navigation"; font.pixelSize: 44; font.weight: Font.DemiBold }
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Android Auto area here is 1170 x 720 (measured on the factory unit)"; color: t.dim; font.pixelSize: 26 }
                        }
                    }

                    // ---- Settings ----
                    Card {
                        anchors.fill: parent
                        visible: opacity > 0
                        opacity: hu.screen === "settings" ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 220 } }
                        Column {
                            anchors { left: parent.left; top: parent.top; margins: 48 }
                            spacing: 30
                            Label { text: "Display"; font.pixelSize: 40; font.weight: Font.DemiBold }
                            Row {
                                spacing: 20
                                Repeater {
                                    model: [{ id: "auto", l: "Auto (light sensor)" }, { id: "day", l: "Day" }, { id: "night", l: "Night" }]
                                    Rectangle {
                                        required property var modelData
                                        width: 340; height: 96; radius: 48
                                        color: root.themeMode === modelData.id ? t.accent : t.raised
                                        Label {
                                            anchors.centerIn: parent; text: modelData.l; font.pixelSize: 28
                                            color: root.themeMode === modelData.id ? t.accentInk : t.fg
                                        }
                                        MouseArea { anchors.fill: parent; onClicked: root.themeMode = modelData.id }
                                    }
                                }
                            }
                            Label { text: "System"; font.pixelSize: 40; font.weight: Font.DemiBold }
                            Label { text: "TiggoOS HMI prototype 0.2  |  panel 1920 x 720 @ 240 dpi"; color: t.dim; font.pixelSize: 28 }
                            Label { text: "Simulation: " + (root.simulate ? "on" : "off") + "  |  keys: 1-6 screens, N theme, R reverse"; color: t.dim; font.pixelSize: 28 }
                        }
                    }
                }

                // Reverse camera: takes over the screen while in R (like factory units)
                Rectangle {
                    anchors.fill: parent
                    color: "#000000"
                    visible: opacity > 0
                    opacity: car.gear === "R" ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                    Shape {   // parking guide lines
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath { strokeColor: "#3ddc84"; strokeWidth: 8; fillColor: "transparent"; startX: 700; startY: 720; PathLine { x: 820; y: 380 } }
                        ShapePath { strokeColor: "#3ddc84"; strokeWidth: 8; fillColor: "transparent"; startX: 1220; startY: 720; PathLine { x: 1100; y: 380 } }
                        ShapePath { strokeColor: "#ffcc00"; strokeWidth: 8; fillColor: "transparent"; startX: 760; startY: 560; PathLine { x: 1160; y: 560 } }
                        ShapePath { strokeColor: "#ff4d4d"; strokeWidth: 8; fillColor: "transparent"; startX: 728; startY: 660; PathLine { x: 1192; y: 660 } }
                    }
                    Row {
                        anchors { left: parent.left; top: parent.top; margins: 40 }
                        spacing: 18
                        Icon { name: "camera"; size: 48; color: "#ffffff" }
                        Text { text: "Rear camera (placeholder: camera interface UNKNOWN)"; color: "#ffffff"; font.pixelSize: 32; anchors.verticalCenter: parent.verticalCenter }
                    }
                }
            }
        }
    }

    // Keyboard shortcuts for desk testing
    Item {
        focus: true
        Keys.onPressed: (e) => {
            const s = ["home", "media", "phone", "maps", "car", "settings"]
            if (e.key >= Qt.Key_1 && e.key <= Qt.Key_6) hu.screen = s[e.key - Qt.Key_1]
            else if (e.key === Qt.Key_N) root.themeMode = root.night ? "day" : "night"
            else if (e.key === Qt.Key_R) car.gear = car.gear === "R" ? "P" : "R"
        }
    }
}
