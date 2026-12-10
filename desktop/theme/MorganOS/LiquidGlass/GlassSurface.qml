import QtQuick

Rectangle {
    id: root

    property bool elevated: false
    property int cornerRadius: Theme.radiusLarge
    property alias contentItem: contentContainer.data

    radius: cornerRadius
    color: elevated ? Theme.surfaceElevated : Theme.surfaceBase
    border.width: 1
    border.color: Theme.borderRim

    // Subtle top-edge specular highlight
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 1
        height: Math.min(parent.height * 0.45, 48)
        radius: Math.max(0, root.cornerRadius - 1)
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: Theme.darkMode ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(1, 1, 1, 0.32)
            }
            GradientStop {
                position: 1.0
                color: "transparent"
            }
        }
        visible: Theme.performanceMode !== "performance"
    }

    Item {
        id: contentContainer
        anchors.fill: parent
    }

    Behavior on color {
        enabled: Theme.animationsEnabled
        ColorAnimation { duration: Theme.animNormal }
    }
}
