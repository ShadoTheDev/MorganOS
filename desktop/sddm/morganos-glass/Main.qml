import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1280
    height: 800

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#11223E" }
        GradientStop { position: 0.55; color: "#1B1B38" }
        GradientStop { position: 1.0; color: "#090F1A" }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            errorLabel.text = "Incorrect password. Please try again."
            passwordField.text = ""
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 18
        width: 340

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatTime(new Date(), "hh:mm")
            color: "#F4F7FB"
            font.pixelSize: 56
            font.weight: Font.Light
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 240
            radius: 20
            color: Qt.rgba(0.11, 0.14, 0.20, 0.72)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.18)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 12

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "MorganOS"
                    color: "#F4F7FB"
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                }

                ComboBox {
                    id: userCombo
                    Layout.fillWidth: true
                    model: userModel
                    textRole: "name"
                    currentIndex: userModel.lastIndex
                }

                TextField {
                    id: passwordField
                    Layout.fillWidth: true
                    echoMode: TextInput.Password
                    placeholderText: "Password"
                    onAccepted: sddm.login(userCombo.currentText, passwordField.text, sessionCombo.currentIndex)
                }

                RowLayout {
                    Layout.fillWidth: true
                    ComboBox {
                        id: sessionCombo
                        Layout.fillWidth: true
                        model: sessionModel
                        textRole: "name"
                        currentIndex: sessionModel.lastIndex
                    }
                    Button {
                        text: "Sign In"
                        onClicked: sddm.login(userCombo.currentText, passwordField.text, sessionCombo.currentIndex)
                    }
                }

                Text {
                    id: errorLabel
                    Layout.alignment: Qt.AlignHCenter
                    color: "#FF6B6B"
                    font.pixelSize: 12
                    text: ""
                }
            }
        }
    }
}
