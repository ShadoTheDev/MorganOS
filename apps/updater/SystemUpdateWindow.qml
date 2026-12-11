import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import MorganOS.LiquidGlass

Window {
    id: win
    width: 900
    height: 640
    visible: true
    title: "System Update — MorganOS"
    color: "#0A101B"

    property string statusText: ""

    Connections {
        target: updateBridge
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
            ColumnLayout {
                spacing: 2
                Text { text: "System Update"; color: Theme.textPrimary; font.pixelSize: 20; font.weight: Font.DemiBold }
                Text {
                    text: "Current Version: " + updateBridge.currentVersion + "  •  Release Channel: " + updateBridge.repoSlug
                    color: Theme.textSecondary; font.pixelSize: 12
                }
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                implicitWidth: 145; height: 34; radius: Theme.radiusPill; color: Theme.accentColor
                Text { anchors.centerIn: parent; text: "Check for Updates"; color: "#FFFFFF"; font.pixelSize: 12; font.weight: Font.DemiBold }
                MouseArea { anchors.fill: parent; onClicked: updateBridge.checkForUpdates() }
            }
        }

        // Release Metadata & Actions
        GlassSurface {
            Layout.fillWidth: true
            height: 220
            cornerRadius: Theme.radiusMedium
            elevated: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spaceLG
                spacing: Theme.spaceSM

                Text {
                    text: updateBridge.updateAvailable
                        ? ("Available Release: " + (updateBridge.latestRelease.name || updateBridge.latestRelease.tag))
                        : "Signed Release Status"
                    color: Theme.textPrimary; font.pixelSize: 15; font.weight: Font.DemiBold
                }

                Text {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    text: updateBridge.latestRelease.changelog || "Click 'Check for Updates' to fetch signed release metadata from GitHub Releases. Raw git pull is never used for OS updates."
                    color: Theme.textSecondary
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSM

                    Rectangle {
                        implicitWidth: 150; height: 32; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text { anchors.centerIn: parent; text: "Download & Verify"; color: Theme.textPrimary; font.pixelSize: 12 }
                        MouseArea { anchors.fill: parent; onClicked: updateBridge.downloadAndVerify() }
                    }

                    Rectangle {
                        implicitWidth: 145; height: 32; radius: Theme.radiusSmall; color: Theme.accentColor
                        Text { anchors.centerIn: parent; text: "Install Verified"; color: "#FFFFFF"; font.pixelSize: 12; font.weight: Font.DemiBold }
                        MouseArea { anchors.fill: parent; onClicked: updateBridge.applyVerifiedUpdate() }
                    }

                    Rectangle {
                        implicitWidth: 95; height: 32; radius: Theme.radiusSmall; color: Theme.surfaceHover
                        Text { anchors.centerIn: parent; text: "Postpone"; color: Theme.textSecondary; font.pixelSize: 12 }
                        MouseArea { anchors.fill: parent; onClicked: updateBridge.postponeUpdate() }
                    }
                }
            }
        }

        // Update History
        Text { text: "Update History"; color: Theme.textPrimary; font.pixelSize: 14; font.weight: Font.DemiBold }

        GlassSurface {
            Layout.fillWidth: true
            Layout.fillHeight: true
            cornerRadius: Theme.radiusMedium

            ListView {
                anchors.fill: parent
                anchors.margins: Theme.spaceSM
                spacing: 6
                clip: true
                model: updateBridge.updateHistory

                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    height: 46
                    radius: Theme.radiusSmall
                    color: Theme.surfaceHover

                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: Theme.spaceMD; anchors.rightMargin: Theme.spaceMD
                        Text { text: modelData.version + " (" + modelData.artifact + ")"; color: Theme.textPrimary; font.pixelSize: 12 }
                        Item { Layout.fillWidth: true }
                        Text { text: modelData.status + "  •  " + modelData.appliedAt; color: Theme.textSecondary; font.pixelSize: 11 }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "No updates applied yet."
                    color: Theme.textMuted; font.pixelSize: 12
                    visible: updateBridge.updateHistory.length === 0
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
