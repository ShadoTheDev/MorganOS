import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MorganOS.LiquidGlass

GlassSurface {
    id: startMenu

    property string userName: "morgan"
    property var pinnedApps: []
    property var recommendedItems: []
    property string searchQuery: ""

    signal appLaunched(string appId)
    signal powerActionRequested(string action)

    width: 600
    height: 640
    cornerRadius: Theme.radiusLarge
    elevated: true

    readonly property var filteredApps: {
        const q = searchQuery.trim().toLowerCase()
        if (!q) return pinnedApps
        return pinnedApps.filter(app => app.name.toLowerCase().indexOf(q) !== -1)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spaceXL
        spacing: Theme.spaceLG

        // Search input
        Rectangle {
            Layout.fillWidth: true
            height: 42
            radius: Theme.radiusPill
            color: Theme.surfaceHover
            border.width: 1
            border.color: searchInput.activeFocus ? Theme.accentColor : Theme.borderSubtle

            TextInput {
                id: searchInput
                anchors.fill: parent
                anchors.leftMargin: Theme.spaceLG
                anchors.rightMargin: Theme.spaceLG
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: 14
                onTextChanged: startMenu.searchQuery = text

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    text: "Search apps, settings, and files..."
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    visible: !searchInput.text && !searchInput.activeFocus
                }
            }
        }

        // Pinned Apps Section
        Text {
            text: startMenu.searchQuery ? "Search Results" : "Pinned"
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 5
            columnSpacing: Theme.spaceMD
            rowSpacing: Theme.spaceMD

            Repeater {
                model: startMenu.filteredApps

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 84
                    radius: Theme.radiusMedium
                    color: appMouse.containsMouse ? Theme.surfaceHover : "transparent"

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: Theme.spaceXS

                        Rectangle {
                            Layout.alignment: Qt.AlignHCenter
                            width: 36
                            height: 36
                            radius: Theme.radiusSmall
                            color: Theme.surfaceActive

                            Text {
                                anchors.centerIn: parent
                                text: modelData.glyph || modelData.name.charAt(0)
                                color: Theme.textPrimary
                                font.family: Theme.fontFamily
                                font.pixelSize: 16
                                font.weight: Font.Bold
                            }
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.maximumWidth: 92
                            text: modelData.name
                            elide: Text.ElideRight
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }
                    }

                    MouseArea {
                        id: appMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: startMenu.appLaunched(modelData.id)
                    }
                }
            }
        }

        // Recommended Section
        Text {
            text: "Recommended"
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: 14
            font.weight: Font.DemiBold
            visible: startMenu.recommendedItems.length > 0 && !startMenu.searchQuery
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceXS
            visible: startMenu.recommendedItems.length > 0 && !startMenu.searchQuery

            Repeater {
                model: startMenu.recommendedItems

                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    height: 36
                    radius: Theme.radiusSmall
                    color: recMouse.containsMouse ? Theme.surfaceHover : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.spaceMD
                        anchors.rightMargin: Theme.spaceMD

                        Text {
                            text: modelData.title
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 13
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: modelData.subtitle || ""
                            color: Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                    }

                    MouseArea {
                        id: recMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: startMenu.appLaunched(modelData.id)
                    }
                }
            }
        }

        // Footer: user profile & power controls
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.borderSubtle
        }

        RowLayout {
            Layout.fillWidth: true

            Text {
                text: startMenu.userName
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.Medium
            }

            Item { Layout.fillWidth: true }

            Repeater {
                model: [
                    { label: "Sleep", action: "sleep" },
                    { label: "Restart", action: "reboot" },
                    { label: "Shut down", action: "poweroff" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    implicitWidth: pwrLabel.implicitWidth + Theme.spaceMD * 2
                    height: 32
                    radius: Theme.radiusSmall
                    color: pwrMouse.containsMouse ? Theme.surfaceHover : "transparent"

                    Text {
                        id: pwrLabel
                        anchors.centerIn: parent
                        text: modelData.label
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                    }

                    MouseArea {
                        id: pwrMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: startMenu.powerActionRequested(modelData.action)
                    }
                }
            }
        }
    }
}
