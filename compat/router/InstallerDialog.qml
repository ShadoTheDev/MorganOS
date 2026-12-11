import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import MorganOS.LiquidGlass

Window {
    id: win
    width: 540
    height: 390
    visible: true
    title: "MorganOS Package Router"
    color: "#0A101B"

    property string statusText: ""

    Connections {
        target: routerBridge
        function onStatusMessage(msg) { win.statusText = msg }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0D182C" }
            GradientStop { position: 1.0; color: "#070B14" }
        }
    }

    GlassSurface {
        anchors.fill: parent
        anchors.margins: Theme.spaceLG
        cornerRadius: Theme.radiusLarge
        elevated: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.spaceLG
            spacing: Theme.spaceMD

            Text {
                text: routerBridge.fileInfo.name
                color: Theme.textPrimary
                font.pixelSize: 18
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text { text: "Ecosystem: " + routerBridge.fileInfo.environment; color: Theme.accentColor; font.pixelSize: 13 }
            Text { text: "Handler: " + routerBridge.fileInfo.manager; color: Theme.textSecondary; font.pixelSize: 12; wrapMode: Text.WordWrap; Layout.fillWidth: true }
            Text { text: "Size: " + routerBridge.fileInfo.sizeBytes + " bytes"; color: Theme.textSecondary; font.pixelSize: 12 }
            Text { text: "SHA-256: " + routerBridge.fileInfo.sha256; color: Theme.textMuted; font.pixelSize: 10; elide: Text.ElideMiddle; Layout.fillWidth: true }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: warnLbl.implicitHeight + 16
                radius: Theme.radiusSmall
                color: Qt.rgba(0.98, 0.80, 0.08, 0.14)
                border.width: 1
                border.color: "#FACC15"

                Text {
                    id: warnLbl
                    anchors.fill: parent
                    anchors.margins: 8
                    text: routerBridge.fileInfo.warning
                    color: "#FDE047"
                    font.pixelSize: 11
                    wrapMode: Text.WordWrap
                }
            }

            Item { Layout.fillHeight: true }

            Text {
                text: win.statusText
                color: Theme.textSecondary
                font.pixelSize: 11
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                visible: win.statusText.length > 0
            }

            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }

                Rectangle {
                    implicitWidth: 90; height: 34; radius: Theme.radiusMedium
                    color: Theme.surfaceActive
                    Text { anchors.centerIn: parent; text: "Cancel"; color: Theme.textPrimary; font.pixelSize: 12 }
                    MouseArea { anchors.fill: parent; onClicked: Qt.quit() }
                }

                Rectangle {
                    implicitWidth: 150; height: 34; radius: Theme.radiusMedium
                    color: Theme.accentColor
                    Text { anchors.centerIn: parent; text: "Consent & Proceed"; color: "#FFFFFF"; font.pixelSize: 12; font.weight: Font.DemiBold }
                    MouseArea { anchors.fill: parent; onClicked: routerBridge.proceedWithConsent() }
                }
            }
        }
    }
}
