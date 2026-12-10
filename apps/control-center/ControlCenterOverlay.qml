import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import MorganOS.LiquidGlass

Item {
    id: root

    property bool panelOpen: false
    property bool editMode: false

    readonly property var allTiles: [
        { id: "wifi", title: "Wi-Fi", active: systemBridge.wifiEnabled },
        { id: "bluetooth", title: "Bluetooth", active: systemBridge.bluetoothEnabled },
        { id: "nightlight", title: "Night Light", active: systemBridge.nightLightEnabled },
        { id: "darkmode", title: Theme.darkMode ? "Dark Glass" : "Light Glass", active: Theme.darkMode }
    ]

    function isTileEnabled(tileId) {
        return systemBridge.enabledTiles.indexOf(tileId) !== -1
    }

    function triggerTile(tileId) {
        if (tileId === "wifi") systemBridge.toggleWifi()
        else if (tileId === "bluetooth") systemBridge.toggleBluetooth()
        else if (tileId === "nightlight") systemBridge.toggleNightLight()
        else if (tileId === "darkmode") Theme.darkMode = !Theme.darkMode
    }

    // Floating corner circle button
    Window {
        id: circleWin
        width: 44
        height: 44
        visible: true
        color: "transparent"
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool

        x: systemBridge.corner === "top-left" ? 16 : (Screen.width - width - 16)
        y: 16

        GlassSurface {
            anchors.fill: parent
            cornerRadius: Theme.radiusPill
            elevated: true

            // Subtle iOS-style control-center bars icon
            Column {
                anchors.centerIn: parent
                spacing: 4
                Repeater {
                    model: 2
                    delegate: Row {
                        spacing: 3
                        Rectangle {
                            width: 10; height: 4; radius: 2
                            color: index === 0 ? Theme.accentColor : Theme.textPrimary
                        }
                        Rectangle {
                            width: 4; height: 4; radius: 2
                            color: Theme.textSecondary
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.panelOpen = !root.panelOpen
            }
        }
    }

    // Customizable iOS-style Control Center popup
    Window {
        id: panelWin
        width: 340
        height: contentCol.implicitHeight + Theme.spaceLG * 2
        visible: root.panelOpen
        color: "transparent"
        flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Popup

        x: systemBridge.corner === "top-left" ? 16 : (Screen.width - width - 16)
        y: 68

        GlassSurface {
            anchors.fill: parent
            cornerRadius: Theme.radiusLarge
            elevated: true

            ColumnLayout {
                id: contentCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.spaceLG
                spacing: Theme.spaceMD

                // Header + Customize button
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: root.editMode ? "Customize Controls" : "Control Center"
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        implicitWidth: editLbl.implicitWidth + Theme.spaceMD * 2
                        height: 26
                        radius: Theme.radiusPill
                        color: root.editMode ? Theme.accentColor : Theme.surfaceActive
                        Text {
                            id: editLbl
                            anchors.centerIn: parent
                            text: root.editMode ? "Done" : "Edit"
                            color: root.editMode ? "#FFFFFF" : Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.editMode = !root.editMode
                        }
                    }
                }

                // Edit mode: Corner selector & slider toggles
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSM
                    visible: root.editMode

                    Text { text: "Trigger Circle Corner"; color: Theme.textSecondary; font.pixelSize: 11 }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceXS
                        Repeater {
                            model: [
                                { id: "top-left", label: "Top Left" },
                                { id: "top-right", label: "Top Right" }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                readonly property bool sel: systemBridge.corner === modelData.id
                                Layout.fillWidth: true
                                height: 30
                                radius: Theme.radiusSmall
                                color: sel ? Theme.accentColor : Theme.surfaceActive
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: sel ? "#FFFFFF" : Theme.textPrimary
                                    font.pixelSize: 11
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: systemBridge.setCorner(modelData.id)
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceXS
                        Rectangle {
                            Layout.fillWidth: true; height: 28; radius: Theme.radiusSmall
                            color: systemBridge.showVolume ? Theme.accentColor : Theme.surfaceActive
                            Text { anchors.centerIn: parent; text: "Volume Slider"; color: Theme.textPrimary; font.pixelSize: 11 }
                            MouseArea { anchors.fill: parent; onClicked: systemBridge.setShowVolume(!systemBridge.showVolume) }
                        }
                        Rectangle {
                            Layout.fillWidth: true; height: 28; radius: Theme.radiusSmall
                            color: systemBridge.showBrightness ? Theme.accentColor : Theme.surfaceActive
                            Text { anchors.centerIn: parent; text: "Brightness Slider"; color: Theme.textPrimary; font.pixelSize: 11 }
                            MouseArea { anchors.fill: parent; onClicked: systemBridge.setShowBrightness(!systemBridge.showBrightness) }
                        }
                    }
                }

                // iOS-style rounded square tiles
                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    columnSpacing: Theme.spaceSM
                    rowSpacing: Theme.spaceSM

                    Repeater {
                        model: root.allTiles
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool enabledTile: root.isTileEnabled(modelData.id)
                            visible: root.editMode || enabledTile
                            Layout.fillWidth: true
                            height: 60
                            radius: Theme.radiusMedium
                            opacity: (root.editMode && !enabledTile) ? 0.45 : 1.0
                            color: modelData.active
                                ? Qt.rgba(Theme.accentColor.r, Theme.accentColor.g, Theme.accentColor.b, 0.30)
                                : Theme.surfaceActive
                            border.width: 1
                            border.color: modelData.active ? Theme.accentColor : Theme.borderSubtle

                            ColumnLayout {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: Theme.spaceMD
                                spacing: 2
                                Text {
                                    text: modelData.title
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 13
                                    font.weight: Font.Medium
                                }
                                Text {
                                    text: root.editMode
                                        ? (enabledTile ? "Shown (tap to hide)" : "Hidden (tap to show)")
                                        : (modelData.active ? "On" : "Off")
                                    color: Theme.textSecondary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    if (root.editMode) systemBridge.toggleTileVisible(modelData.id)
                                    else root.triggerTile(modelData.id)
                                }
                            }
                        }
                    }
                }

                // iOS-style pill sliders
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSM
                    visible: systemBridge.showVolume || systemBridge.showBrightness

                    RowLayout {
                        Layout.fillWidth: true
                        visible: systemBridge.showVolume
                        Text { text: "Audio"; color: Theme.textSecondary; font.pixelSize: 12; Layout.preferredWidth: 68 }
                        Slider {
                            Layout.fillWidth: true
                            from: 0; to: 1
                            value: systemBridge.volumeLevel
                            onMoved: systemBridge.setVolumeLevel(value)
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        visible: systemBridge.showBrightness
                        Text { text: "Bright"; color: Theme.textSecondary; font.pixelSize: 12; Layout.preferredWidth: 68 }
                        Slider {
                            Layout.fillWidth: true
                            from: 0.1; to: 1
                            value: systemBridge.brightnessLevel
                            onMoved: systemBridge.setBrightnessLevel(value)
                        }
                    }
                }

                // Liquid Glass performance tier
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXS
                    Repeater {
                        model: [
                            { id: "full", label: "Full Glass" },
                            { id: "reduced", label: "Reduced" },
                            { id: "performance", label: "Perf" }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool sel: Theme.performanceMode === modelData.id
                            Layout.fillWidth: true
                            height: 28
                            radius: Theme.radiusSmall
                            color: sel ? Theme.accentColor : Theme.surfaceActive
                            Text {
                                anchors.centerIn: parent
                                text: modelData.label
                                color: sel ? "#FFFFFF" : Theme.textPrimary
                                font.pixelSize: 11
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: Theme.performanceMode = modelData.id
                            }
                        }
                    }
                }
            }
        }
    }
}
