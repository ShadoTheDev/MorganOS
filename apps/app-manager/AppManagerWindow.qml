import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import MorganOS.LiquidGlass

Window {
    id: win
    width: 1020
    height: 680
    visible: true
    title: "Application Manager — MorganOS"
    color: "#0A101B"

    property string activeEnv: "All"
    property string statusText: ""

    Connections {
        target: appBridge
        function onStatusMessage(msg) { win.statusText = msg }
    }

    function applyFilter() {
        appBridge.filterApps(win.activeEnv, searchField.text)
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
            Text {
                text: "Unified Application Manager"
                color: Theme.textPrimary
                font.pixelSize: 20
                font.weight: Font.DemiBold
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                implicitWidth: 86; height: 32; radius: Theme.radiusPill; color: Theme.surfaceActive
                Text { anchors.centerIn: parent; text: "Refresh"; color: Theme.textPrimary; font.pixelSize: 12 }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        appBridge.refresh()
                        win.applyFilter()
                    }
                }
            }
        }

        // Ecosystem filter tabs + search + quick pacman install
        GlassSurface {
            Layout.fillWidth: true
            height: 92
            cornerRadius: Theme.radiusMedium

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spaceSM
                spacing: Theme.spaceXS

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXS

                    Repeater {
                        model: ["All", "Linux", "Windows", "Android", "macOS"]
                        delegate: Rectangle {
                            required property string modelData
                            implicitWidth: envLbl.implicitWidth + 20
                            height: 28
                            radius: Theme.radiusSmall
                            color: win.activeEnv === modelData ? Theme.accentColor : Theme.surfaceActive
                            Text { id: envLbl; anchors.centerIn: parent; text: modelData; color: Theme.textPrimary; font.pixelSize: 12 }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    win.activeEnv = modelData
                                    win.applyFilter()
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        width: 240; height: 28; radius: Theme.radiusSmall; color: Theme.surfaceHover
                        border.width: 1; border.color: pkgInput.activeFocus ? Theme.accentColor : Theme.borderSubtle
                        TextInput {
                            id: pkgInput
                            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.textPrimary; font.pixelSize: 11
                            onAccepted: { appBridge.installPacmanPackage(text); text = "" }
                            Text {
                                anchors.fill: parent; verticalAlignment: Text.AlignVCenter
                                text: "Install Pacman pkg (Enter)..."
                                color: Theme.textMuted; font.pixelSize: 11
                                visible: !pkgInput.text && !pkgInput.activeFocus
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 32
                    radius: Theme.radiusSmall
                    color: Theme.surfaceHover
                    border.width: 1; border.color: searchField.activeFocus ? Theme.accentColor : Theme.borderSubtle
                    TextInput {
                        id: searchField
                        anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.textPrimary; font.pixelSize: 12
                        onTextChanged: win.applyFilter()
                        Text {
                            anchors.fill: parent; verticalAlignment: Text.AlignVCenter
                            text: "Search applications across Linux, Windows, Android, macOS..."
                            color: Theme.textMuted; font.pixelSize: 12
                            visible: !searchField.text && !searchField.activeFocus
                        }
                    }
                }
            }
        }

        // Application List
        GlassSurface {
            Layout.fillWidth: true
            Layout.fillHeight: true
            cornerRadius: Theme.radiusMedium

            ListView {
                anchors.fill: parent
                anchors.margins: Theme.spaceSM
                spacing: 6
                clip: true
                model: appBridge.apps

                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    height: 54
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
                            Text {
                                text: modelData.environment + "  •  " + modelData.source + "  •  " + modelData.category + " (" + modelData.status + ")"
                                color: Theme.textSecondary
                                font.pixelSize: 11
                            }
                        }

                        Rectangle {
                            implicitWidth: 76; height: 30; radius: Theme.radiusSmall; color: Theme.accentColor
                            Text { anchors.centerIn: parent; text: "Launch"; color: "#FFFFFF"; font.pixelSize: 12; font.weight: Font.DemiBold }
                            MouseArea { anchors.fill: parent; onClicked: appBridge.launchApp(modelData.command) }
                        }
                    }
                }
            }
        }

        Text {
            text: win.statusText
            color: Theme.textSecondary
            font.pixelSize: 11
            visible: win.statusText.length > 0
        }
    }
}
