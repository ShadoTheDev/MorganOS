import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import MorganOS.LiquidGlass

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Layout.minimumWidth: 260
    Layout.minimumHeight: 280
    Layout.preferredWidth: 300
    Layout.preferredHeight: 320

    property var tasksList: []

    function loadTasks() {
        try {
            const parsed = JSON.parse(Plasmoid.configuration.tasksJson)
            tasksList = Array.isArray(parsed) ? parsed : []
        } catch (e) {
            tasksList = []
        }
    }

    function saveTasks(nextList) {
        tasksList = nextList
        Plasmoid.configuration.tasksJson = JSON.stringify(nextList)
    }

    function addTask(title) {
        const clean = title.trim()
        if (!clean) return
        const next = tasksList.slice()
        next.push({ text: clean, done: false })
        saveTasks(next)
    }

    function toggleTask(idx) {
        const next = tasksList.slice()
        next[idx] = { text: next[idx].text, done: !next[idx].done }
        saveTasks(next)
    }

    function removeTask(idx) {
        const next = tasksList.slice()
        next.splice(idx, 1)
        saveTasks(next)
    }

    Component.onCompleted: loadTasks()

    preferredRepresentation: fullRepresentation

    fullRepresentation: GlassSurface {
        anchors.fill: parent
        implicitWidth: 300
        implicitHeight: 320
        cornerRadius: Theme.radiusLarge
        elevated: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.spaceMD
            spacing: Theme.spaceSM

            Text {
                text: "Tasks"
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceXS

                Rectangle {
                    Layout.fillWidth: true
                    height: 32
                    radius: Theme.radiusSmall
                    color: Theme.surfaceHover
                    border.width: 1
                    border.color: taskInput.activeFocus ? Theme.accentColor : Theme.borderSubtle

                    TextInput {
                        id: taskInput
                        anchors.fill: parent
                        anchors.leftMargin: Theme.spaceSM
                        anchors.rightMargin: Theme.spaceSM
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        onAccepted: {
                            root.addTask(text)
                            text = ""
                        }

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "Add a task..."
                            color: Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            visible: !taskInput.text && !taskInput.activeFocus
                        }
                    }
                }

                Rectangle {
                    width: 32; height: 32; radius: Theme.radiusSmall
                    color: Theme.accentColor
                    Text { anchors.centerIn: parent; text: "+"; color: "#FFFFFF"; font.pixelSize: 16; font.weight: Font.Bold }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.addTask(taskInput.text)
                            taskInput.text = ""
                        }
                    }
                }
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Theme.spaceXS
                clip: true
                model: root.tasksList

                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 34
                    radius: Theme.radiusSmall
                    color: Theme.surfaceActive

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.spaceSM
                        anchors.rightMargin: Theme.spaceSM
                        spacing: Theme.spaceSM

                        Rectangle {
                            width: 16; height: 16; radius: 4
                            color: modelData.done ? Theme.accentColor : "transparent"
                            border.width: 1.5
                            border.color: modelData.done ? Theme.accentColor : Theme.textSecondary
                            MouseArea { anchors.fill: parent; onClicked: root.toggleTask(index) }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: modelData.text
                            elide: Text.ElideRight
                            color: modelData.done ? Theme.textMuted : Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.strikeout: modelData.done
                            MouseArea { anchors.fill: parent; onClicked: root.toggleTask(index) }
                        }

                        Text {
                            text: "x"
                            color: Theme.textMuted
                            font.pixelSize: 12
                            MouseArea { anchors.fill: parent; onClicked: root.removeTask(index) }
                        }
                    }
                }
            }
        }
    }
}
