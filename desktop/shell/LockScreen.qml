import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MorganOS.LiquidGlass

Item {
    id: lockScreen

    property string userName: "morgan"
    property string currentTime: Qt.formatTime(new Date(), "hh:mm")
    property string currentDate: Qt.formatDate(new Date(), "dddd, MMMM d")

    signal unlockRequested(string password)
    signal powerActionRequested(string action)

    Timer {
        interval: 15000
        running: lockScreen.visible
        repeat: true
        onTriggered: {
            const now = new Date()
            lockScreen.currentTime = Qt.formatTime(now, "hh:mm")
            lockScreen.currentDate = Qt.formatDate(now, "dddd, MMMM d")
        }
    }

    // Scrim over wallpaper
    Rectangle {
        anchors.fill: parent
        color: Theme.darkMode ? Qt.rgba(0.04, 0.06, 0.10, 0.72) : Qt.rgba(0.92, 0.95, 0.99, 0.65)
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: Theme.spaceLG
        width: 340

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: lockScreen.currentTime
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: 64
            font.weight: Font.Light
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: lockScreen.currentDate
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: 16
        }

        GlassSurface {
            Layout.fillWidth: true
            Layout.preferredHeight: 200
            cornerRadius: Theme.radiusLarge
            elevated: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spaceLG
                spacing: Theme.spaceMD

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    width: 56
                    height: 56
                    radius: Theme.radiusPill
                    color: Theme.accentColor

                    Text {
                        anchors.centerIn: parent
                        text: lockScreen.userName.charAt(0).toUpperCase()
                        color: "#FFFFFF"
                        font.family: Theme.fontFamily
                        font.pixelSize: 22
                        font.weight: Font.Bold
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: lockScreen.userName
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: 15
                    font.weight: Font.Medium
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 38
                    radius: Theme.radiusPill
                    color: Theme.surfaceHover
                    border.width: 1
                    border.color: pwdInput.activeFocus ? Theme.accentColor : Theme.borderSubtle

                    TextInput {
                        id: pwdInput
                        anchors.fill: parent
                        anchors.leftMargin: Theme.spaceMD
                        anchors.rightMargin: Theme.spaceMD
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        onAccepted: {
                            lockScreen.unlockRequested(text)
                            text = ""
                        }

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "Password (Enter to unlock)"
                            color: Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            visible: !pwdInput.text && !pwdInput.activeFocus
                        }
                    }
                }
            }
        }
    }
}
