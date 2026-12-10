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

    property bool locked: false
    property bool switcherVisible: false

    // Simulated wallpaper backdrop
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.darkMode ? "#13294B" : "#B8D4F5" }
            GradientStop { position: 0.55; color: Theme.darkMode ? "#1C1B3A" : "#D4D2F2" }
            GradientStop { position: 1.0; color: Theme.darkMode ? "#0B101B" : "#E8EEF7" }
        }
    }

    // Top-left helper bar for previewing Lock Screen & Window Switcher
    GlassSurface {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: Theme.spaceMD
        width: 310
        height: 40
        cornerRadius: Theme.radiusPill
        visible: !preview.locked

        Row {
            anchors.centerIn: parent
            spacing: Theme.spaceMD
            Text {
                text: "Preview Lock"
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: 12
                MouseArea { anchors.fill: parent; onClicked: preview.locked = true }
            }
            Text {
                text: "|"
                color: Theme.textMuted
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }
            Text {
                text: "Toggle Alt+Tab"
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: 12
                MouseArea { anchors.fill: parent; onClicked: preview.switcherVisible = !preview.switcherVisible }
            }
        }
    }

    readonly property var sampleApps: [
        { id: "dolphin", name: "Files", glyph: "F" },
        { id: "konsole", name: "Terminal", glyph: ">" },
        { id: "settings", name: "Settings", glyph: "S" },
        { id: "diagnostics", name: "Diagnostics", glyph: "D" },
        { id: "updater", name: "System Update", glyph: "U" }
    ]

    WindowSwitcher {
        anchors.centerIn: parent
        visible: preview.switcherVisible && !preview.locked
        onWindowSelected: preview.switcherVisible = false
    }

    StartMenu {
        id: startMenu
        visible: taskbar.startMenuOpen && !preview.locked
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: taskbar.top
        anchors.bottomMargin: Theme.spaceMD
        pinnedApps: preview.sampleApps
        recommendedItems: [
            { id: "diagnostics", title: "System Monitor & Diagnostics", subtitle: "Phase 3" },
            { id: "updater", title: "System Update", subtitle: "Phase 8" }
        ]
    }

    ControlCenter {
        id: controlCenter
        visible: taskbar.controlCenterOpen && !preview.locked
        anchors.right: parent.right
        anchors.bottom: taskbar.top
        anchors.margins: Theme.spaceMD
    }

    NotificationCenter {
        id: notificationCenter
        visible: taskbar.notificationCenterOpen && !preview.locked
        anchors.right: parent.right
        anchors.bottom: taskbar.top
        anchors.margins: Theme.spaceMD
    }

    Taskbar {
        id: taskbar
        visible: !preview.locked
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.spaceMD
        pinnedApps: preview.sampleApps
        runningApps: ["dolphin", "konsole"]
        startMenuOpen: false
        onStartMenuToggled: {
            startMenuOpen = !startMenuOpen
            controlCenterOpen = false
            notificationCenterOpen = false
        }
        onControlCenterToggled: {
            controlCenterOpen = !controlCenterOpen
            startMenuOpen = false
            notificationCenterOpen = false
        }
        onNotificationCenterToggled: {
            notificationCenterOpen = !notificationCenterOpen
            startMenuOpen = false
            controlCenterOpen = false
        }
    }

    LockScreen {
        anchors.fill: parent
        visible: preview.locked
        onUnlockRequested: preview.locked = false
    }
}
