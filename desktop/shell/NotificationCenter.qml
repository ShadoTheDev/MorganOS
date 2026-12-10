import QtQuick
import QtQuick.Layouts
import MorganOS.LiquidGlass

GlassSurface {
    id: notificationCenter

    property bool doNotDisturb: false
    property var notifications: [
        { id: "1", app: "MorganOS", title: "Liquid Glass Shell Ready", body: "Phase 2B desktop surfaces loaded.", time: "Now" },
        { id: "2", app: "System Update", title: "Git Release Channel", body: "Signed release verification will activate in Phase 8.", time: "2m ago" }
    ]

    signal clearAllRequested()

    width: 360
    height: 460
    cornerRadius: Theme.radiusLarge
    elevated: true

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spaceLG
        spacing: Theme.spaceMD

        RowLayout {
            Layout.fillWidth: true

            Text {
                text: "Notifications"
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                implicitWidth: dndLbl.implicitWidth + Theme.spaceMD * 2
                height: 28
                radius: Theme.radiusPill
                color: notificationCenter.doNotDisturb ? Theme.accentColor : Theme.surfaceActive

                Text {
                    id: dndLbl
                    anchors.centerIn: parent
                    text: notificationCenter.doNotDisturb ? "DND On" : "DND Off"
                    color: notificationCenter.doNotDisturb ? "#FFFFFF" : Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: notificationCenter.doNotDisturb = !notificationCenter.doNotDisturb
                }
            }

            Rectangle {
                implicitWidth: clrLbl.implicitWidth + Theme.spaceMD * 2
                height: 28
                radius: Theme.radiusPill
                color: clrMouse.containsMouse ? Theme.surfaceHover : Theme.surfaceActive

                Text {
                    id: clrLbl
                    anchors.centerIn: parent
                    text: "Clear"
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                MouseArea {
                    id: clrMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        notificationCenter.notifications = []
                        notificationCenter.clearAllRequested()
                    }
                }
            }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Theme.spaceSM
            clip: true
            model: notificationCenter.notifications

            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                implicitHeight: notifCol.implicitHeight + Theme.spaceMD * 2
                radius: Theme.radiusMedium
                color: Theme.surfaceActive
                border.width: 1
                border.color: Theme.borderSubtle

                ColumnLayout {
                    id: notifCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: Theme.spaceMD
                    spacing: 3

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: modelData.app; color: Theme.accentColor; font.family: Theme.fontFamily; font.pixelSize: 11; font.weight: Font.DemiBold }
                        Item { Layout.fillWidth: true }
                        Text { text: modelData.time; color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: 10 }
                    }
                    Text { text: modelData.title; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 13; font.weight: Font.Medium; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    Text { text: modelData.body; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 12; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                }
            }

            Text {
                anchors.centerIn: parent
                text: "No new notifications"
                color: Theme.textMuted
                font.family: Theme.fontFamily
                font.pixelSize: 13
                visible: notificationCenter.notifications.length === 0
            }
        }
    }
}
