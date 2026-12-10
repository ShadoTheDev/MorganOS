import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import MorganOS.LiquidGlass

Window {
    id: win
    width: 960
    height: 640
    visible: true
    title: "Settings — MorganOS"
    color: "#0A101B"

    property string activeSection: "appearance"
    property string statusText: ""

    Connections {
        target: settingsBridge
        function onStatusMessage(msg) { win.statusText = msg }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0D182C" }
            GradientStop { position: 1.0; color: "#070B14" }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Theme.spaceLG
        spacing: Theme.spaceLG

        // Sidebar
        GlassSurface {
            Layout.preferredWidth: 220
            Layout.fillHeight: true
            cornerRadius: Theme.radiusLarge
            elevated: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spaceMD
                spacing: Theme.spaceXS

                Text {
                    text: "MorganOS Settings"
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    Layout.bottomMargin: Theme.spaceSM
                }

                Repeater {
                    model: [
                        { id: "appearance", label: "Liquid Glass" },
                        { id: "system", label: "System & Hardware" },
                        { id: "developer", label: "Developer & Logs" }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        height: 38
                        radius: Theme.radiusMedium
                        color: win.activeSection === modelData.id ? Theme.accentColor : Theme.surfaceHover
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: Theme.spaceMD
                            text: modelData.label
                            color: Theme.textPrimary
                            font.pixelSize: 13
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: win.activeSection = modelData.id
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // Content Area
        GlassSurface {
            Layout.fillWidth: true
            Layout.fillHeight: true
            cornerRadius: Theme.radiusLarge

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spaceXL
                spacing: Theme.spaceLG

                // Appearance Section
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceMD
                    visible: win.activeSection === "appearance"

                    Text { text: "Liquid Glass & Control Center"; color: Theme.textPrimary; font.pixelSize: 18; font.weight: Font.DemiBold }

                    Text { text: "Visual Performance Mode"; color: Theme.textSecondary; font.pixelSize: 13 }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSM
                        Repeater {
                            model: [
                                { id: "full", label: "Full Liquid Glass" },
                                { id: "reduced", label: "Reduced Transparency" },
                                { id: "performance", label: "Performance Mode" }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true; height: 42; radius: Theme.radiusMedium
                                color: settingsBridge.performanceMode === modelData.id ? Theme.accentColor : Theme.surfaceActive
                                Text { anchors.centerIn: parent; text: modelData.label; color: Theme.textPrimary; font.pixelSize: 12 }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        Theme.performanceMode = modelData.id
                                        settingsBridge.setPerformanceMode(modelData.id)
                                    }
                                }
                            }
                        }
                    }

                    Text { text: "Control Center Circle Corner"; color: Theme.textSecondary; font.pixelSize: 13 }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSM
                        Repeater {
                            model: [
                                { id: "top-left", label: "Top Left" },
                                { id: "top-right", label: "Top Right" }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true; height: 40; radius: Theme.radiusMedium
                                color: settingsBridge.controlCenterCorner === modelData.id ? Theme.accentColor : Theme.surfaceActive
                                Text { anchors.centerIn: parent; text: modelData.label; color: Theme.textPrimary; font.pixelSize: 12 }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: settingsBridge.setControlCenterCorner(modelData.id)
                                }
                            }
                        }
                    }
                }

                // System & Hardware (KDE KCMs)
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceMD
                    visible: win.activeSection === "system"

                    Text { text: "System & Hardware (KDE Plasma)"; color: Theme.textPrimary; font.pixelSize: 18; font.weight: Font.DemiBold }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: Theme.spaceMD
                        rowSpacing: Theme.spaceMD

                        Repeater {
                            model: [
                                { kcm: "kcm_networkmanagement", title: "Network & Wi-Fi" },
                                { kcm: "kcm_bluetooth", title: "Bluetooth" },
                                { kcm: "kcm_pulseaudio", title: "Audio & PipeWire" },
                                { kcm: "kcm_kscreen", title: "Display & Scaling" },
                                { kcm: "kcm_users", title: "Users & Accounts" },
                                { kcm: "kcm_powerdevilprofilesconfig", title: "Power Management" }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true; height: 56; radius: Theme.radiusMedium
                                color: Theme.surfaceActive
                                border.width: 1; border.color: Theme.borderSubtle
                                Text { anchors.centerIn: parent; text: modelData.title; color: Theme.textPrimary; font.pixelSize: 13 }
                                MouseArea { anchors.fill: parent; onClicked: settingsBridge.openKcm(modelData.kcm) }
                            }
                        }
                    }
                }

                // Developer & Diagnostics
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceMD
                    visible: win.activeSection === "developer"

                    Text { text: "Developer & Diagnostics"; color: Theme.textPrimary; font.pixelSize: 18; font.weight: Font.DemiBold }

                    Rectangle {
                        Layout.fillWidth: true; height: 54; radius: Theme.radiusMedium
                        color: settingsBridge.developerMode ? Theme.accentColor : Theme.surfaceActive
                        Text {
                            anchors.centerIn: parent
                            text: settingsBridge.developerMode ? "Developer Mode: Enabled (Verbose Journald)" : "Developer Mode: Disabled"
                            color: Theme.textPrimary; font.pixelSize: 13
                        }
                        MouseArea { anchors.fill: parent; onClicked: settingsBridge.setDeveloperMode(!settingsBridge.developerMode) }
                    }

                    Rectangle {
                        Layout.fillWidth: true; height: 48; radius: Theme.radiusMedium
                        color: Theme.surfaceActive
                        Text { anchors.centerIn: parent; text: "Open System Monitor & Diagnostics"; color: Theme.textPrimary; font.pixelSize: 13 }
                        MouseArea { anchors.fill: parent; onClicked: settingsBridge.openDiagnostics() }
                    }
                }

                Item { Layout.fillHeight: true }

                Text {
                    text: win.statusText
                    color: Theme.textSecondary
                    font.pixelSize: 11
                    visible: win.statusText.length > 0
                }
            }
        }
    }
}
