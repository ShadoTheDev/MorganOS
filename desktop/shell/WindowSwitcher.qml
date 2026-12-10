import QtQuick
import QtQuick.Layouts
import MorganOS.LiquidGlass

GlassSurface {
    id: switcher

    property var windows: [
        { id: "dolphin", title: "Files — Home", app: "Dolphin" },
        { id: "konsole", title: "morgan@morganos:~", app: "Konsole" },
        { id: "diagnostics", title: "System Monitor & Diagnostics", app: "MorganOS" }
    ]
    property int currentIndex: 0

    signal windowSelected(string id)

    implicitWidth: Math.min(680, Math.max(320, windowsRow.implicitWidth + Theme.spaceXL * 2))
    height: 168
    cornerRadius: Theme.radiusLarge
    elevated: true

    RowLayout {
        id: windowsRow
        anchors.centerIn: parent
        spacing: Theme.spaceMD

        Repeater {
            model: switcher.windows

            delegate: Rectangle {
                required property var modelData
                required property int index
                readonly property bool isSelected: index === switcher.currentIndex

                width: 180
                height: 120
                radius: Theme.radiusMedium
                color: isSelected ? Theme.surfaceActive : Theme.surfaceHover
                border.width: isSelected ? 2 : 1
                border.color: isSelected ? Theme.accentColor : Theme.borderSubtle

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Theme.spaceMD
                    spacing: Theme.spaceXS

                    Text {
                        text: modelData.app
                        color: Theme.accentColor
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                    Item { Layout.fillHeight: true }
                    Text {
                        text: modelData.title
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        switcher.currentIndex = index
                        switcher.windowSelected(modelData.id)
                    }
                }
            }
        }
    }
}
