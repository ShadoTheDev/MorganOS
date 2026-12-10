import QtQuick
import QtQuick.Layouts
import MorganOS.LiquidGlass

GlassSurface {
    id: taskbar

    property bool centerAligned: true
    property bool startMenuOpen: false
    property bool controlCenterOpen: false
    property bool notificationCenterOpen: false
    property var pinnedApps: []
    property var runningApps: []
    property string currentTime: Qt.formatTime(new Date(), "hh:mm AP")
    property string currentDate: Qt.formatDate(new Date(), "yyyy-MM-dd")

    signal startMenuToggled()
    signal controlCenterToggled()
    signal notificationCenterToggled()
    signal appActivated(string appId)

    height: 54
    cornerRadius: Theme.radiusLarge
    elevated: false

    Timer {
        interval: 15000
        running: true
        repeat: true
        onTriggered: {
            const now = new Date()
            taskbar.currentTime = Qt.formatTime(now, "hh:mm AP")
            taskbar.currentDate = Qt.formatDate(now, "yyyy-MM-dd")
        }
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: Theme.spaceMD
        anchors.rightMargin: Theme.spaceMD

        // Center-aligned or left-aligned dock group
        RowLayout {
            id: appRow
            spacing: Theme.spaceXS
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: taskbar.centerAligned ? parent.horizontalCenter : undefined
            anchors.left: taskbar.centerAligned ? undefined : parent.left

            // Start button
            Rectangle {
                id: startBtn
                width: 40
                height: 40
                radius: Theme.radiusMedium
                color: taskbar.startMenuOpen
                    ? Theme.surfaceActive
                    : (startMouse.containsMouse ? Theme.surfaceHover : "transparent")

                Rectangle {
                    anchors.centerIn: parent
                    width: 18
                    height: 18
                    radius: 5
                    color: Theme.accentColor
                }

                MouseArea {
                    id: startMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: taskbar.startMenuToggled()
                }
            }

            // Pinned & running application buttons
            Repeater {
                model: taskbar.pinnedApps

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool isRunning: taskbar.runningApps.indexOf(modelData.id) !== -1

                    width: 40
                    height: 40
                    radius: Theme.radiusMedium
                    color: itemMouse.containsMouse ? Theme.surfaceHover : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: modelData.glyph || modelData.name.charAt(0)
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }

                    // Running indicator pill
                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: isRunning ? 14 : 0
                        height: 3
                        radius: Theme.radiusPill
                        color: Theme.accentColor
                        visible: isRunning
                    }

                    MouseArea {
                        id: itemMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: taskbar.appActivated(modelData.id)
                    }
                }
            }
        }

        // System tray + clock cluster (always right-aligned)
        RowLayout {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spaceSM

            Rectangle {
                id: quickSettingsBtn
                implicitWidth: statusRow.implicitWidth + Theme.spaceMD * 2
                height: 36
                radius: Theme.radiusMedium
                color: taskbar.controlCenterOpen
                    ? Theme.surfaceActive
                    : (qsMouse.containsMouse ? Theme.surfaceHover : "transparent")

                RowLayout {
                    id: statusRow
                    anchors.centerIn: parent
                    spacing: Theme.spaceSM

                    Text { text: "Wi-Fi"; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 12 }
                    Text { text: "Vol"; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 12 }
                    Text { text: "Bat"; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 12 }
                }

                MouseArea {
                    id: qsMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: taskbar.controlCenterToggled()
                }
            }

            Rectangle {
                id: clockBtn
                implicitWidth: clockCol.implicitWidth + Theme.spaceMD * 2
                height: 36
                radius: Theme.radiusMedium
                color: taskbar.notificationCenterOpen
                    ? Theme.surfaceActive
                    : (clockMouse.containsMouse ? Theme.surfaceHover : "transparent")

                ColumnLayout {
                    id: clockCol
                    anchors.centerIn: parent
                    spacing: 0

                    Text {
                        Layout.alignment: Qt.AlignRight
                        text: taskbar.currentTime
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                    Text {
                        Layout.alignment: Qt.AlignRight
                        text: taskbar.currentDate
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }
                }

                MouseArea {
                    id: clockMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: taskbar.notificationCenterToggled()
                }
            }
        }
    }
}
