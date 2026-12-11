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

    property date displayDate: new Date()
    property int viewYear: displayDate.getFullYear()
    property int viewMonth: displayDate.getMonth()
    property int selectedDay: displayDate.getDate()

    readonly property var monthNames: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]

    function daysInMonth(year, month) {
        return new Date(year, month + 1, 0).getDate()
    }

    function firstWeekday(year, month) {
        return new Date(year, month, 1).getDay()
    }

    function prevMonth() {
        if (viewMonth === 0) { viewMonth = 11; viewYear -= 1 }
        else { viewMonth -= 1 }
    }

    function nextMonth() {
        if (viewMonth === 11) { viewMonth = 0; viewYear += 1 }
        else { viewMonth += 1 }
    }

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

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: root.monthNames[root.viewMonth] + " " + root.viewYear
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 26; height: 26; radius: Theme.radiusSmall
                    color: prevMouse.containsMouse ? Theme.surfaceHover : "transparent"
                    Text { anchors.centerIn: parent; text: "<"; color: Theme.textSecondary; font.pixelSize: 13 }
                    MouseArea { id: prevMouse; anchors.fill: parent; hoverEnabled: true; onClicked: root.prevMonth() }
                }

                Rectangle {
                    width: 26; height: 26; radius: Theme.radiusSmall
                    color: nextMouse.containsMouse ? Theme.surfaceHover : "transparent"
                    Text { anchors.centerIn: parent; text: ">"; color: Theme.textSecondary; font.pixelSize: 13 }
                    MouseArea { id: nextMouse; anchors.fill: parent; hoverEnabled: true; onClicked: root.nextMonth() }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                columnSpacing: 2

                Repeater {
                    model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
                    delegate: Text {
                        required property string modelData
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 7
                columnSpacing: 2
                rowSpacing: 2

                Repeater {
                    model: 42
                    delegate: Rectangle {
                        required property int index
                        readonly property int offset: root.firstWeekday(root.viewYear, root.viewMonth)
                        readonly property int totalDays: root.daysInMonth(root.viewYear, root.viewMonth)
                        readonly property int dayNum: index - offset + 1
                        readonly property bool validDay: dayNum >= 1 && dayNum <= totalDays
                        readonly property date now: new Date()
                        readonly property bool isToday: validDay
                            && root.viewYear === now.getFullYear()
                            && root.viewMonth === now.getMonth()
                            && dayNum === now.getDate()
                        readonly property bool isSelected: validDay && dayNum === root.selectedDay

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Theme.radiusSmall
                        color: isToday
                            ? Theme.accentColor
                            : (isSelected ? Theme.surfaceActive : (dayMouse.containsMouse && validDay ? Theme.surfaceHover : "transparent"))

                        Text {
                            anchors.centerIn: parent
                            text: validDay ? String(dayNum) : ""
                            color: isToday ? "#FFFFFF" : Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.weight: isToday ? Font.Bold : Font.Normal
                        }

                        MouseArea {
                            id: dayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: validDay
                            onClicked: root.selectedDay = dayNum
                        }
                    }
                }
            }
        }
    }
}
