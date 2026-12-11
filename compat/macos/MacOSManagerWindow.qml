import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import MorganOS.LiquidGlass

Window {
    id: win
    width: 960
    height: 660
    visible: true
    title: "macOS Compatibility (Experimental) — MorganOS"
    color: "#0A101B"

    property string statusText: ""

    Connections {
        target: macBridge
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
            Text { text: "macOS Compatibility (Experimental)"; color: Theme.textPrimary; font.pixelSize: 20; font.weight: Font.DemiBold }
            Item { Layout.fillWidth: true }
            Rectangle {
                implicitWidth: expLbl.implicitWidth + 24; height: 32; radius: Theme.radiusPill
                color: macBridge.experimentalEnabled ? Theme.accentColor : Theme.surfaceActive
                Text {
                    id: expLbl
                    anchors.centerIn: parent
                    text: macBridge.experimentalEnabled ? "Experimental Mode: ON" : "Experimental Mode: OFF (Default)"
                    color: Theme.textPrimary; font.pixelSize: 12
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: macBridge.setExperimentalEnabled(!macBridge.experimentalEnabled)
                }
            }
        }

        // Honest technical & legal limitation banner
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: noticeLbl.implicitHeight + 16
            radius: Theme.radiusSmall
            color: Qt.rgba(0.98, 0.80, 0.08, 0.14)
            border.width: 1
            border.color: "#FACC15"

            Text {
                id: noticeLbl
                anchors.fill: parent
                anchors.margins: 8
                text: "Experimental: Darling does not provide universal macOS compatibility (many GUI frameworks, AppKit/Metal apps, and kernel-dependent binaries will not run). No proprietary Apple OS components are distributed. Darling CLI: " + (macBridge.darlingInstalled ? "Installed" : "Not Installed")
                color: "#FDE047"
                font.pixelSize: 11
                wrapMode: Text.WordWrap
            }
        }

        // .app Bundle Inspector & Launcher
        GlassSurface {
            Layout.fillWidth: true
            height: 154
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
                            id: bundleInput
                            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.textPrimary; font.pixelSize: 12
                            text: macBridge.initialTarget
                            Text {
                                anchors.fill: parent; verticalAlignment: Text.AlignVCenter
                                text: "Path to macOS .app bundle..."
                                color: Theme.textMuted; font.pixelSize: 12
                                visible: !bundleInput.text && !bundleInput.activeFocus
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: 90; height: 32; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text { anchors.centerIn: parent; text: "Inspect"; color: Theme.textPrimary; font.pixelSize: 12 }
                        MouseArea { anchors.fill: parent; onClicked: macBridge.inspectBundle(bundleInput.text) }
                    }

                    Rectangle {
                        implicitWidth: 110; height: 32; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text { anchors.centerIn: parent; text: "Register App"; color: Theme.textPrimary; font.pixelSize: 12 }
                        MouseArea { anchors.fill: parent; onClicked: macBridge.registerBundle(bundleInput.text) }
                    }

                    Rectangle {
                        implicitWidth: 125; height: 32; radius: Theme.radiusSmall
                        color: macBridge.experimentalEnabled ? Theme.accentColor : Theme.surfaceHover
                        Text { anchors.centerIn: parent; text: "Launch (Darling)"; color: Theme.textPrimary; font.pixelSize: 12 }
                        MouseArea { anchors.fill: parent; onClicked: macBridge.launchBundle(bundleInput.text) }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: macBridge.inspectedBundle.valid
                        ? ("Bundle: " + macBridge.inspectedBundle.name + " (" + macBridge.inspectedBundle.bundleId + " v" + macBridge.inspectedBundle.version + ") -> " + macBridge.inspectedBundle.executable)
                        : (macBridge.inspectedBundle.error || "Inspect a .app bundle to view Info.plist metadata.")
                    color: macBridge.inspectedBundle.valid ? Theme.textPrimary : Theme.textSecondary
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }

        // Registered Experimental macOS Apps
        GlassSurface {
            Layout.fillWidth: true
            Layout.fillHeight: true
            cornerRadius: Theme.radiusMedium

            ListView {
                anchors.fill: parent
                anchors.margins: Theme.spaceSM
                spacing: 6
                clip: true
                model: macBridge.macosApps

                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    height: 50
                    radius: Theme.radiusSmall
                    color: Theme.surfaceHover

                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: Theme.spaceMD; anchors.rightMargin: Theme.spaceMD
                        ColumnLayout {
                            Layout.fillWidth: true; spacing: 2
                            Text { text: modelData.name + " (Experimental)"; color: Theme.textPrimary; font.pixelSize: 13 }
                            Text { text: modelData.command; color: Theme.textSecondary; font.pixelSize: 11; elide: Text.ElideMiddle; Layout.fillWidth: true }
                        }
                        Rectangle {
                            implicitWidth: 74; height: 28; radius: Theme.radiusSmall; color: Theme.surfaceActive
                            Text { anchors.centerIn: parent; text: "Remove"; color: "#F87171"; font.pixelSize: 11 }
                            MouseArea { anchors.fill: parent; onClicked: macBridge.removeApp(modelData.id) }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "No experimental macOS applications registered."
                    color: Theme.textMuted; font.pixelSize: 12
                    visible: macBridge.macosApps.length === 0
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
