import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import MorganOS.LiquidGlass

Window {
    id: win
    width: 1020
    height: 700
    visible: true
    title: "Windows Application Manager — MorganOS"
    color: "#0A101B"

    property string selectedPrefix: winBridge.prefixes.length > 0 ? winBridge.prefixes[0] : "default"
    property string selectedRunner: winBridge.availableRunners.length > 0 ? winBridge.availableRunners[0] : "wine"
    property string statusText: ""

    Connections {
        target: winBridge
        function onStatusMessage(msg) { win.statusText = msg }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0D182C" }
            GradientStop { position: 1.0; color: "#070B14" }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spaceLG
        spacing: Theme.spaceMD

        RowLayout {
            Layout.fillWidth: true
            Text { text: "Windows Application Manager"; color: Theme.textPrimary; font.pixelSize: 20; font.weight: Font.DemiBold }
            Item { Layout.fillWidth: true }
            Rectangle {
                implicitWidth: 165; height: 32; radius: Theme.radiusPill
                color: winBridge.kvmAvailable ? Theme.surfaceActive : Theme.surfaceHover
                Text { anchors.centerIn: parent; text: "Optional KVM/QEMU VM"; color: Theme.textPrimary; font.pixelSize: 11 }
                MouseArea { anchors.fill: parent; onClicked: winBridge.openVmManager() }
            }
        }

        // Launch .exe / .msi + Prefix creation
        GlassSurface {
            Layout.fillWidth: true
            height: 136
            cornerRadius: Theme.radiusMedium

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spaceMD
                spacing: Theme.spaceSM

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSM

                    Rectangle {
                        Layout.fillWidth: true; height: 32; radius: Theme.radiusSmall
                        color: Theme.surfaceHover; border.width: 1; border.color: Theme.borderSubtle
                        TextInput {
                            id: installerInput
                            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.textPrimary; font.pixelSize: 12
                            text: winBridge.initialInstaller
                            Text {
                                anchors.fill: parent; verticalAlignment: Text.AlignVCenter
                                text: "Path to .exe or .msi installer..."
                                color: Theme.textMuted; font.pixelSize: 12
                                visible: !installerInput.text && !installerInput.activeFocus
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: 120; height: 32; radius: Theme.radiusSmall; color: Theme.accentColor
                        Text { anchors.centerIn: parent; text: "Run in Prefix"; color: "#FFFFFF"; font.pixelSize: 12; font.weight: Font.DemiBold }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: winBridge.launchInstaller(installerInput.text, win.selectedPrefix, win.selectedRunner)
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSM

                    Rectangle {
                        width: 180; height: 30; radius: Theme.radiusSmall
                        color: Theme.surfaceHover; border.width: 1; border.color: Theme.borderSubtle
                        TextInput {
                            id: newPrefixInput
                            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.textPrimary; font.pixelSize: 11
                            Text {
                                anchors.fill: parent; verticalAlignment: Text.AlignVCenter
                                text: "New prefix name..."
                                color: Theme.textMuted; font.pixelSize: 11
                                visible: !newPrefixInput.text && !newPrefixInput.activeFocus
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: 100; height: 30; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text { anchors.centerIn: parent; text: "Create Prefix"; color: Theme.textPrimary; font.pixelSize: 11 }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: { winBridge.createPrefix(newPrefixInput.text); newPrefixInput.text = "" }
                        }
                    }

                    Rectangle {
                        implicitWidth: 110; height: 30; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text { anchors.centerIn: parent; text: "Install DXVK"; color: Theme.textPrimary; font.pixelSize: 11 }
                        MouseArea { anchors.fill: parent; onClicked: winBridge.runWinetricks(win.selectedPrefix, "dxvk") }
                    }

                    Item { Layout.fillWidth: true }
                    Text { text: "Active Prefix: " + win.selectedPrefix + "  |  Runner: " + win.selectedRunner; color: Theme.textSecondary; font.pixelSize: 11 }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSM
                    Rectangle {
                        width: 200; height: 28; radius: Theme.radiusSmall; color: Theme.surfaceHover
                        TextInput {
                            id: regNameInput
                            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                            verticalAlignment: TextInput.AlignVCenter; color: Theme.textPrimary; font.pixelSize: 11
                            Text { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; text: "Shortcut app name..."; color: Theme.textMuted; font.pixelSize: 11; visible: !regNameInput.text && !regNameInput.activeFocus }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; height: 28; radius: Theme.radiusSmall; color: Theme.surfaceHover
                        TextInput {
                            id: regExeInput
                            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                            verticalAlignment: TextInput.AlignVCenter; color: Theme.textPrimary; font.pixelSize: 11
                            Text { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; text: "Installed .exe path inside prefix..."; color: Theme.textMuted; font.pixelSize: 11; visible: !regExeInput.text && !regExeInput.activeFocus }
                        }
                    }
                    Rectangle {
                        implicitWidth: 130; height: 28; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text { anchors.centerIn: parent; text: "Register Shortcut"; color: Theme.textPrimary; font.pixelSize: 11 }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: { winBridge.registerApp(regNameInput.text, regExeInput.text, win.selectedPrefix); regNameInput.text = ""; regExeInput.text = "" }
                        }
                    }
                }
            }
        }

        // Registered Windows Applications List
        GlassSurface {
            Layout.fillWidth: true
            Layout.fillHeight: true
            cornerRadius: Theme.radiusMedium

            ListView {
                anchors.fill: parent
                anchors.margins: Theme.spaceSM
                spacing: 6
                clip: true
                model: winBridge.installedApps

                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    height: 52
                    radius: Theme.radiusSmall
                    color: Theme.surfaceHover

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.spaceMD
                        anchors.rightMargin: Theme.spaceMD
                        spacing: Theme.spaceMD

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Text { text: modelData.name; color: Theme.textPrimary; font.pixelSize: 13; font.weight: Font.Medium }
                            Text { text: "Prefix: " + modelData.prefix + "  •  " + modelData.exe; color: Theme.textSecondary; font.pixelSize: 11; elide: Text.ElideMiddle; Layout.fillWidth: true }
                        }

                        Rectangle {
                            implicitWidth: 74; height: 28; radius: Theme.radiusSmall; color: Theme.surfaceActive
                            Text { anchors.centerIn: parent; text: "Remove"; color: "#F87171"; font.pixelSize: 11 }
                            MouseArea { anchors.fill: parent; onClicked: winBridge.removeApp(modelData.id) }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "No Windows applications registered yet. Compatibility is not universal; check logs in ~/ .local/share/morganos/logs/ on failure."
                    color: Theme.textMuted
                    font.pixelSize: 12
                    visible: winBridge.installedApps.length === 0
                }
            }
        }

        Text {
            text: win.statusText
            color: Theme.textSecondary
            font.pixelSize: 11
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            visible: win.statusText.length > 0
        }
    }
}
