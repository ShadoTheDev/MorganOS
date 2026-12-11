import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import MorganOS.LiquidGlass

Window {
    id: win
    width: 980
    height: 680
    visible: true
    title: "Android Compatibility & Settings — MorganOS"
    color: "#0A101B"

    property string statusText: ""

    Connections {
        target: androidBridge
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
            Text { text: "Android Compatibility (Waydroid)"; color: Theme.textPrimary; font.pixelSize: 20; font.weight: Font.DemiBold }
            Item { Layout.fillWidth: true }
            Rectangle {
                implicitWidth: 130; height: 32; radius: Theme.radiusPill; color: Theme.surfaceActive
                Text { anchors.centerIn: parent; text: "Shared Files"; color: Theme.textPrimary; font.pixelSize: 12 }
                MouseArea { anchors.fill: parent; onClicked: androidBridge.openSharedFolder() }
            }
            Rectangle {
                implicitWidth: 86; height: 32; radius: Theme.radiusPill; color: Theme.surfaceActive
                Text { anchors.centerIn: parent; text: "Refresh"; color: Theme.textPrimary; font.pixelSize: 12 }
                MouseArea { anchors.fill: parent; onClicked: androidBridge.refresh() }
            }
        }

        // Environment Status Cards
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceMD

            Repeater {
                model: [
                    { label: "Waydroid CLI", val: androidBridge.waydroidInstalled ? "Installed" : "Not Installed (AUR)" },
                    { label: "Kernel BinderFS", val: androidBridge.binderReady ? "Ready" : "Not Loaded" },
                    { label: "Container Service", val: androidBridge.containerActive ? "Running" : "Stopped" }
                ]
                delegate: GlassSurface {
                    required property var modelData
                    Layout.fillWidth: true; height: 64; cornerRadius: Theme.radiusMedium; elevated: true
                    ColumnLayout {
                        anchors.centerIn: parent; spacing: 2
                        Text { Layout.alignment: Qt.AlignHCenter; text: modelData.label; color: Theme.textSecondary; font.pixelSize: 11 }
                        Text { Layout.alignment: Qt.AlignHCenter; text: modelData.val; color: Theme.textPrimary; font.pixelSize: 14; font.weight: Font.DemiBold }
                    }
                }
            }
        }

        // Setup & APK Installer
        GlassSurface {
            Layout.fillWidth: true
            height: 108
            cornerRadius: Theme.radiusMedium

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spaceMD
                spacing: Theme.spaceSM

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSM

                    Rectangle {
                        implicitWidth: 160; height: 32; radius: Theme.radiusSmall; color: Theme.accentColor
                        Text { anchors.centerIn: parent; text: "Init Google-Free (Default)"; color: "#FFFFFF"; font.pixelSize: 11; font.weight: Font.DemiBold }
                        MouseArea { anchors.fill: parent; onClicked: androidBridge.initializeEnvironment(false) }
                    }

                    Rectangle {
                        implicitWidth: 165; height: 32; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text { anchors.centerIn: parent; text: "Init with Google Services"; color: Theme.textPrimary; font.pixelSize: 11 }
                        MouseArea { anchors.fill: parent; onClicked: androidBridge.initializeEnvironment(true) }
                    }

                    Rectangle {
                        implicitWidth: 145; height: 32; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text {
                            anchors.centerIn: parent
                            text: androidBridge.containerActive ? "Stop Container" : "Start Container"
                            color: Theme.textPrimary; font.pixelSize: 11
                        }
                        MouseArea { anchors.fill: parent; onClicked: androidBridge.toggleContainer() }
                    }

                    Rectangle {
                        implicitWidth: 140; height: 32; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text { anchors.centerIn: parent; text: "Sync to Launcher"; color: Theme.textPrimary; font.pixelSize: 11 }
                        MouseArea { anchors.fill: parent; onClicked: androidBridge.syncToUnifiedLauncher() }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSM
                    Rectangle {
                        Layout.fillWidth: true; height: 32; radius: Theme.radiusSmall
                        color: Theme.surfaceHover; border.width: 1; border.color: Theme.borderSubtle
                        TextInput {
                            id: apkInput
                            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.textPrimary; font.pixelSize: 12
                            text: androidBridge.initialApk
                            Text {
                                anchors.fill: parent; verticalAlignment: Text.AlignVCenter
                                text: "Path to .apk package..."
                                color: Theme.textMuted; font.pixelSize: 12
                                visible: !apkInput.text && !apkInput.activeFocus
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: 110; height: 32; radius: Theme.radiusSmall; color: Theme.accentColor
                        Text { anchors.centerIn: parent; text: "Install APK"; color: "#FFFFFF"; font.pixelSize: 12; font.weight: Font.DemiBold }
                        MouseArea { anchors.fill: parent; onClicked: androidBridge.installApk(apkInput.text) }
                    }
                }
            }
        }

        // Installed Android Apps
        GlassSurface {
            Layout.fillWidth: true
            Layout.fillHeight: true
            cornerRadius: Theme.radiusMedium

            ListView {
                anchors.fill: parent
                anchors.margins: Theme.spaceSM
                spacing: 6
                clip: true
                model: androidBridge.androidApps

                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    height: 50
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
                            Text { text: modelData.package; color: Theme.textSecondary; font.pixelSize: 11 }
                        }

                        Rectangle {
                            implicitWidth: 76; height: 28; radius: Theme.radiusSmall; color: Theme.accentColor
                            Text { anchors.centerIn: parent; text: "Launch"; color: "#FFFFFF"; font.pixelSize: 11; font.weight: Font.DemiBold }
                            MouseArea { anchors.fill: parent; onClicked: androidBridge.launchAndroidApp(modelData.package) }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: androidBridge.waydroidInstalled
                        ? "Start the Waydroid container and initialize Android to list apps."
                        : "Waydroid is an AUR package (not preinstalled in base ISO). Install 'waydroid' on Arch to enable Android apps."
                    color: Theme.textMuted
                    font.pixelSize: 12
                    visible: androidBridge.androidApps.length === 0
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
