import QtQml

// Creates the HMI window with the head unit profile (Main.qml has required properties).
QtObject {
    property var window
    Component.onCompleted: {
        const c = Qt.createComponent(Qt.resolvedUrl("Main.qml"))
        window = c.createObject(null, {
            designWidth: 1920, designHeight: 720, hasCluster: false,
            uiScale: Number(Qt.application.arguments.find(a => a.startsWith("--scale="))?.slice(8) ?? 0.66)
        })
        if (!window) console.error(c.errorString())
    }
}
