import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    color: "#0A1324"

    property int stage: 0

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#0A1324" }
        GradientStop { position: 0.5; color: "#132240" }
        GradientStop { position: 1.0; color: "#070B14" }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 16

        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            width: 84
            height: 84
            radius: 24
            color: Qt.rgba(0.22, 0.60, 1.0, 0.18)
            border.width: 1.5
            border.color: Qt.rgba(1, 1, 1, 0.25)

            Text {
                anchors.centerIn: parent
                text: "M"
                color: "#F4F7FB"
                font.pixelSize: 40
                font.weight: Font.Bold
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: "MorganOS"
            color: "#F4F7FB"
            font.pixelSize: 28
            font.weight: Font.DemiBold
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: "Starting Liquid Glass Desktop..."
            color: "#B6C0D1"
            font.pixelSize: 13
        }
    }
}
