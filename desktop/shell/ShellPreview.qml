import QtQuick
import QtQuick.Window
import MorganOS.LiquidGlass

Window {
    id: preview
    width: 1280
    height: 760
    visible: true
    title: "MorganOS Liquid Glass Shell Preview"
    color: "#0C121E"

    // Simulated wallpaper backdrop
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#13294B" }
            GradientStop { position: 0.55; color: "#1C1B3A" }
            GradientStop { position: 1.0; color: "#0B101B" }
        }
    }

    readonly property var sampleApps: [
        { id: "dolphin", name: "Files", glyph: "F" },
        { id: "konsole", name: "Terminal", glyph: ">" },
        { id: "settings", name: "Settings", glyph: "S" },
        { id: "diagnostics", name: "Diagnostics", glyph: "D" },
        { id: "updater", name: "System Update", glyph: "U" }
    ]

    StartMenu {
        id: startMenu
        visible: taskbar.startMenuOpen
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: taskbar.top
        anchors.bottomMargin: Theme.spaceMD
        pinnedApps: preview.sampleApps
        recommendedItems: [
            { id: "diagnostics", title: "System Monitor & Diagnostics", subtitle: "Phase 3" },
            { id: "updater", title: "System Update", subtitle: "Phase 8" }
        ]
    }

    Taskbar {
        id: taskbar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.spaceMD
        pinnedApps: preview.sampleApps
        runningApps: ["dolphin", "konsole"]
        startMenuOpen: true
        onStartMenuToggled: startMenuOpen = !startMenuOpen
    }
}
