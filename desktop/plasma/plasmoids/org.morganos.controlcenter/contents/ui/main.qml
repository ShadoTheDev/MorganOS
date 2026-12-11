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
    preferredRepresentation: compactRepresentation
    switchWidth: 240
    switchHeight: 240

    Layout.minimumWidth: 44
    Layout.minimumHeight: 44
    Layout.preferredWidth: 48
    Layout.preferredHeight: 48

    compactRepresentation: GlassSurface {
        id: circleBtn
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
        id: ccRoot
        implicitWidth: 340
        implicitHeight: 410
        Layout.minimumWidth: 320
        Layout.minimumHeight: 380
        cornerRadius: Theme.radiusLarge
        elevated: true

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

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.spaceLG
            spacing: Theme.spaceMD

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: ccRoot.editMode ? "Customize Controls" : "Control Center"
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
                    color: ccRoot.editMode ? Theme.accentColor : Theme.surfaceActive
                    Text {
                        id: editLbl
                        anchors.centerIn: parent
                        text: ccRoot.editMode ? "Done" : "Edit"
                        color: ccRoot.editMode ? "#FFFFFF" : Theme.textPrimary
                        font.pixelSize: 11
                    }
                    MouseArea { anchors.fill: parent; onClicked: ccRoot.editMode = !ccRoot.editMode }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceXS
                visible: ccRoot.editMode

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
                        { id: "wifi", title: "Wi-Fi", active: ccRoot.wifiEnabled },
                        { id: "bluetooth", title: "Bluetooth", active: ccRoot.bluetoothEnabled },
                        { id: "nightlight", title: "Night Light", active: ccRoot.nightLightEnabled },
                        { id: "darkmode", title: Theme.darkMode ? "Dark Glass" : "Light Glass", active: Theme.darkMode }
                    ]

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool shown: ccRoot.isTileEnabled(modelData.id)
                        visible: ccRoot.editMode || shown
                        Layout.fillWidth: true
                        height: 58
                        radius: Theme.radiusMedium
                        opacity: (ccRoot.editMode && !shown) ? 0.45 : 1.0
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
                                text: ccRoot.editMode ? (shown ? "Shown" : "Hidden") : (modelData.active ? "On" : "Off")
                                color: Theme.textSecondary; font.pixelSize: 11
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                if (ccRoot.editMode) {
                                    ccRoot.toggleTileVisible(modelData.id)
                                    return
                                }
                                if (modelData.id === "wifi") {
                                    ccRoot.wifiEnabled = !ccRoot.wifiEnabled
                                    ccRoot.runCmd("nmcli radio wifi " + (ccRoot.wifiEnabled ? "on" : "off"))
                                } else if (modelData.id === "bluetooth") {
                                    ccRoot.bluetoothEnabled = !ccRoot.bluetoothEnabled
                                    ccRoot.runCmd("bluetoothctl power " + (ccRoot.bluetoothEnabled ? "on" : "off"))
                                } else if (modelData.id === "nightlight") {
                                    ccRoot.nightLightEnabled = !ccRoot.nightLightEnabled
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
                        value: ccRoot.volumeLevel
                        onMoved: {
                            ccRoot.volumeLevel = value
                            ccRoot.runCmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + value.toFixed(2))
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
                        value: ccRoot.brightnessLevel
                        onMoved: {
                            ccRoot.brightnessLevel = value
                            ccRoot.runCmd("brightnessctl set " + Math.round(value * 100) + "%")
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
