import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support
import MorganOS.LiquidGlass

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    property bool wifiEnabled: true
    property bool bluetoothEnabled: false
    property bool nightLightEnabled: false
    property real volumeLevel: 0.70
    property real brightnessLevel: 0.85
    property bool editMode: false

    Plasma5Support.DataSource {
        id: execSource
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => {
            disconnectSource(sourceName)
        }
    }

    function runCmd(cmd) {
        execSource.connectSource(cmd)
    }

    function isTileEnabled(tileId) {
        return String(Plasmoid.configuration.enabledTiles).split(",").indexOf(tileId) !== -1
    }

    function toggleTileVisible(tileId) {
        var list = String(Plasmoid.configuration.enabledTiles).split(",").filter(t => t.length > 0)
        var idx = list.indexOf(tileId)
        if (idx !== -1) list.splice(idx, 1)
        else list.push(tileId)
        Plasmoid.configuration.enabledTiles = list.join(",")
    }

    compactRepresentation: GlassSurface {
        implicitWidth: 44
        implicitHeight: 44
        cornerRadius: Theme.radiusPill
        elevated: true

        Column {
            anchors.centerIn: parent
            spacing: 4
            Repeater {
                model: 2
                delegate: Row {
                    spacing: 3
                    Rectangle { width: 10; height: 4; radius: 2; color: index === 0 ? Theme.accentColor : Theme.textPrimary }
                    Rectangle { width: 4; height: 4; radius: 2; color: Theme.textSecondary }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    fullRepresentation: GlassSurface {
        implicitWidth: 340
        implicitHeight: 410
        cornerRadius: Theme.radiusLarge
        elevated: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.spaceLG
            spacing: Theme.spaceMD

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
                    implicitWidth: editLbl.implicitWidth + 20
                    height: 26
                    radius: Theme.radiusPill
                    color: root.editMode ? Theme.accentColor : Theme.surfaceActive
                    Text {
                        id: editLbl
                        anchors.centerIn: parent
                        text: root.editMode ? "Done" : "Edit"
                        color: root.editMode ? "#FFFFFF" : Theme.textPrimary
                        font.pixelSize: 11
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.editMode = !root.editMode }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceXS
                visible: root.editMode

                Rectangle {
                    Layout.fillWidth: true; height: 28; radius: Theme.radiusSmall
                    color: Plasmoid.configuration.showVolume ? Theme.accentColor : Theme.surfaceActive
                    Text { anchors.centerIn: parent; text: "Audio Slider"; color: Theme.textPrimary; font.pixelSize: 11 }
                    MouseArea { anchors.fill: parent; onClicked: Plasmoid.configuration.showVolume = !Plasmoid.configuration.showVolume }
                }
                Rectangle {
                    Layout.fillWidth: true; height: 28; radius: Theme.radiusSmall
                    color: Plasmoid.configuration.showBrightness ? Theme.accentColor : Theme.surfaceActive
                    Text { anchors.centerIn: parent; text: "Brightness Slider"; color: Theme.textPrimary; font.pixelSize: 11 }
                    MouseArea { anchors.fill: parent; onClicked: Plasmoid.configuration.showBrightness = !Plasmoid.configuration.showBrightness }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Theme.spaceSM
                rowSpacing: Theme.spaceSM

                Repeater {
                    model: [
                        { id: "wifi", title: "Wi-Fi", active: root.wifiEnabled },
                        { id: "bluetooth", title: "Bluetooth", active: root.bluetoothEnabled },
                        { id: "nightlight", title: "Night Light", active: root.nightLightEnabled },
                        { id: "darkmode", title: Theme.darkMode ? "Dark Glass" : "Light Glass", active: Theme.darkMode }
                    ]

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool shown: root.isTileEnabled(modelData.id)
                        visible: root.editMode || shown
                        Layout.fillWidth: true
                        height: 58
                        radius: Theme.radiusMedium
                        opacity: (root.editMode && !shown) ? 0.45 : 1.0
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
                            Text { text: modelData.title; color: Theme.textPrimary; font.pixelSize: 13; font.weight: Font.Medium }
                            Text {
                                text: root.editMode ? (shown ? "Shown" : "Hidden") : (modelData.active ? "On" : "Off")
                                color: Theme.textSecondary; font.pixelSize: 11
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if (root.editMode) {
                                    root.toggleTileVisible(modelData.id)
                                    return
                                }
                                if (modelData.id === "wifi") {
                                    root.wifiEnabled = !root.wifiEnabled
                                    root.runCmd("nmcli radio wifi " + (root.wifiEnabled ? "on" : "off"))
                                } else if (modelData.id === "bluetooth") {
                                    root.bluetoothEnabled = !root.bluetoothEnabled
                                    root.runCmd("bluetoothctl power " + (root.bluetoothEnabled ? "on" : "off"))
                                } else if (modelData.id === "nightlight") {
                                    root.nightLightEnabled = !root.nightLightEnabled
                                } else if (modelData.id === "darkmode") {
                                    Theme.darkMode = !Theme.darkMode
                                }
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceSM
                visible: Plasmoid.configuration.showVolume || Plasmoid.configuration.showBrightness

                RowLayout {
                    Layout.fillWidth: true
                    visible: Plasmoid.configuration.showVolume
                    Text { text: "Audio"; color: Theme.textSecondary; font.pixelSize: 12; Layout.preferredWidth: 68 }
                    Slider {
                        Layout.fillWidth: true
                        from: 0; to: 1
                        value: root.volumeLevel
                        onMoved: {
                            root.volumeLevel = value
                            root.runCmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + value.toFixed(2))
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    visible: Plasmoid.configuration.showBrightness
                    Text { text: "Bright"; color: Theme.textSecondary; font.pixelSize: 12; Layout.preferredWidth: 68 }
                    Slider {
                        Layout.fillWidth: true
                        from: 0.1; to: 1
                        value: root.brightnessLevel
                        onMoved: {
                            root.brightnessLevel = value
                            root.runCmd("brightnessctl set " + Math.round(value * 100) + "%")
                        }
                    }
                }
            }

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
                        Layout.fillWidth: true; height: 28; radius: Theme.radiusSmall
                        color: sel ? Theme.accentColor : Theme.surfaceActive
                        Text { anchors.centerIn: parent; text: modelData.label; color: sel ? "#FFFFFF" : Theme.textPrimary; font.pixelSize: 11 }
                        MouseArea { anchors.fill: parent; onClicked: Theme.performanceMode = modelData.id }
                    }
                }
            }
        }
    }
}
