import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MorganOS.LiquidGlass

GlassSurface {
    id: controlCenter

    property bool wifiEnabled: true
    property bool bluetoothEnabled: true
    property bool nightLightEnabled: false
    property real volumeLevel: 0.72
    property real brightnessLevel: 0.85

    signal performanceModeSelected(string mode)
    signal settingsRequested()

    width: 360
    height: 430
    cornerRadius: Theme.radiusLarge
    elevated: true

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spaceLG
        spacing: Theme.spaceMD

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Control Center"
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                implicitWidth: settingsLbl.implicitWidth + Theme.spaceMD * 2
                height: 28
                radius: Theme.radiusPill
                color: settingsMouse.containsMouse ? Theme.surfaceHover : Theme.surfaceActive
                Text {
                    id: settingsLbl
                    anchors.centerIn: parent
                    text: "Settings"
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }
                MouseArea {
                    id: settingsMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: controlCenter.settingsRequested()
                }
            }
        }

        // Quick toggles grid
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: Theme.spaceSM
            rowSpacing: Theme.spaceSM

            Repeater {
                model: [
                    { key: "wifi", title: "Wi-Fi", active: controlCenter.wifiEnabled },
                    { key: "bt", title: "Bluetooth", active: controlCenter.bluetoothEnabled },
                    { key: "night", title: "Night Light", active: controlCenter.nightLightEnabled },
                    { key: "theme", title: Theme.darkMode ? "Dark Glass" : "Light Glass", active: Theme.darkMode }
                ]

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    height: 54
                    radius: Theme.radiusMedium
                    color: modelData.active
                        ? Qt.rgba(Theme.accentColor.r, Theme.accentColor.g, Theme.accentColor.b, 0.28)
                        : (tileMouse.containsMouse ? Theme.surfaceHover : Theme.surfaceActive)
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
                            text: modelData.active ? "On" : "Off"
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                    }

                    MouseArea {
                        id: tileMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            if (modelData.key === "wifi") controlCenter.wifiEnabled = !controlCenter.wifiEnabled
                            else if (modelData.key === "bt") controlCenter.bluetoothEnabled = !controlCenter.bluetoothEnabled
                            else if (modelData.key === "night") controlCenter.nightLightEnabled = !controlCenter.nightLightEnabled
                            else if (modelData.key === "theme") Theme.darkMode = !Theme.darkMode
                        }
                    }
                }
            }
        }

        // Sliders
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSM

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Volume"; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 12; Layout.preferredWidth: 74 }
                Slider {
                    Layout.fillWidth: true
                    from: 0; to: 1
                    value: controlCenter.volumeLevel
                    onMoved: controlCenter.volumeLevel = value
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Text { text: "Brightness"; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 12; Layout.preferredWidth: 74 }
                Slider {
                    Layout.fillWidth: true
                    from: 0.1; to: 1
                    value: controlCenter.brightnessLevel
                    onMoved: controlCenter.brightnessLevel = value
                }
            }
        }

        // Liquid Glass performance tier selector
        Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

        Text {
            text: "Liquid Glass Mode"
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceXS

            Repeater {
                model: [
                    { id: "full", label: "Full" },
                    { id: "reduced", label: "Reduced" },
                    { id: "performance", label: "Performance" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool selected: Theme.performanceMode === modelData.id
                    Layout.fillWidth: true
                    height: 34
                    radius: Theme.radiusSmall
                    color: selected ? Theme.accentColor : (modeMouse.containsMouse ? Theme.surfaceHover : Theme.surfaceActive)

                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        color: selected ? "#FFFFFF" : Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: selected ? Font.DemiBold : Font.Normal
                    }

                    MouseArea {
                        id: modeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            Theme.performanceMode = modelData.id
                            controlCenter.performanceModeSelected(modelData.id)
                        }
                    }
                }
            }
        }
    }
}
