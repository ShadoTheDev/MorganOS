import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import MorganOS.LiquidGlass

Window {
    id: win
    width: 1080
    height: 700
    visible: true
    title: "System Monitor & Diagnostics — MorganOS"
    color: "#0A101B"

    property string activeCategory: "ALL"
    property string activeSeverity: "ALL"
    property string statusText: ""

    Connections {
        target: diagBridge
        function onStatusMessage(msg) {
            win.statusText = msg
        }
    }

    function applyFilter() {
        diagBridge.queryLogs(win.activeSeverity, win.activeCategory, searchField.text)
    }

    function severityColor(sev) {
        if (sev === "CRITICAL" || sev === "ERROR") return "#F87171"
        if (sev === "WARNING") return "#FACC15"
        if (sev === "DEBUG") return "#A78BFA"
        return "#3898FF"
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0D182C" }
            GradientStop { position: 1.0; color: "#070B14" }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spaceLG
        spacing: Theme.spaceMD

        // Header & Developer Mode
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceMD

            Text {
                text: "System Monitor & Diagnostics"
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: 20
                font.weight: Font.DemiBold
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                implicitWidth: devLbl.implicitWidth + Theme.spaceMD * 2
                height: 32
                radius: Theme.radiusPill
                color: diagBridge.developerMode ? Theme.accentColor : Theme.surfaceActive

                Text {
                    id: devLbl
                    anchors.centerIn: parent
                    text: diagBridge.developerMode ? "Developer Mode: ON" : "Developer Mode: OFF"
                    color: diagBridge.developerMode ? "#FFFFFF" : Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        diagBridge.setDeveloperMode(!diagBridge.developerMode)
                        win.applyFilter()
                    }
                }
            }

            Rectangle {
                implicitWidth: refLbl.implicitWidth + Theme.spaceMD * 2
                height: 32
                radius: Theme.radiusPill
                color: Theme.surfaceActive
                Text { id: refLbl; anchors.centerIn: parent; text: "Refresh"; color: Theme.textPrimary; font.pixelSize: 12 }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        diagBridge.refreshHealth()
                        win.applyFilter()
                    }
                }
            }
        }

        // Health Overview Cards
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceMD

            Repeater {
                model: [
                    { label: "RAM Used", val: (diagBridge.health.memoryPct || 0) + "%" },
                    { label: "Root Disk", val: (diagBridge.health.diskPct || 0) + "%" },
                    { label: "Uptime", val: diagBridge.health.uptime || "n/a" },
                    { label: "Failed Units", val: String(diagBridge.health.failedUnits || 0) }
                ]

                delegate: GlassSurface {
                    required property var modelData
                    Layout.fillWidth: true
                    height: 68
                    cornerRadius: Theme.radiusMedium
                    elevated: true

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 2
                        Text { Layout.alignment: Qt.AlignHCenter; text: modelData.label; color: Theme.textSecondary; font.pixelSize: 11 }
                        Text { Layout.alignment: Qt.AlignHCenter; text: modelData.val; color: Theme.textPrimary; font.pixelSize: 18; font.weight: Font.Bold }
                    }
                }
            }
        }

        // Filter & Search Bar
        GlassSurface {
            Layout.fillWidth: true
            height: 92
            cornerRadius: Theme.radiusMedium

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spaceSM
                spacing: Theme.spaceXS

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXS

                    Repeater {
                        model: ["ALL", "BOOT", "KERNEL", "KWIN", "PACMAN"]
                        delegate: Rectangle {
                            required property string modelData
                            implicitWidth: catLbl.implicitWidth + 18
                            height: 28
                            radius: Theme.radiusSmall
                            color: win.activeCategory === modelData ? Theme.accentColor : Theme.surfaceActive
                            Text { id: catLbl; anchors.centerIn: parent; text: modelData; color: Theme.textPrimary; font.pixelSize: 11 }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    win.activeCategory = modelData
                                    win.applyFilter()
                                }
                            }
                        }
                    }

                    Item { Layout.preferredWidth: 12 }

                    Repeater {
                        model: ["ALL", "DEBUG", "INFO", "WARNING", "ERROR", "CRITICAL"]
                        delegate: Rectangle {
                            required property string modelData
                            implicitWidth: sevLbl.implicitWidth + 16
                            height: 28
                            radius: Theme.radiusSmall
                            color: win.activeSeverity === modelData ? Theme.accentColor : Theme.surfaceHover
                            Text { id: sevLbl; anchors.centerIn: parent; text: modelData; color: Theme.textPrimary; font.pixelSize: 11 }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    win.activeSeverity = modelData
                                    win.applyFilter()
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSM

                    Rectangle {
                        Layout.fillWidth: true
                        height: 32
                        radius: Theme.radiusSmall
                        color: Theme.surfaceHover
                        border.width: 1
                        border.color: searchField.activeFocus ? Theme.accentColor : Theme.borderSubtle

                        TextInput {
                            id: searchField
                            anchors.fill: parent
                            anchors.leftMargin: Theme.spaceSM
                            anchors.rightMargin: Theme.spaceSM
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.textPrimary
                            font.pixelSize: 12
                            onTextChanged: win.applyFilter()

                            Text {
                                anchors.fill: parent
                                verticalAlignment: Text.AlignVCenter
                                text: "Filter journald messages or systemd units..."
                                color: Theme.textMuted
                                font.pixelSize: 12
                                visible: !searchField.text && !searchField.activeFocus
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: expTxt.implicitWidth + 20; height: 32; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text { id: expTxt; anchors.centerIn: parent; text: "Export .txt"; color: Theme.textPrimary; font.pixelSize: 11 }
                        MouseArea { anchors.fill: parent; onClicked: diagBridge.exportLogs("txt") }
                    }

                    Rectangle {
                        implicitWidth: expLog.implicitWidth + 20; height: 32; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text { id: expLog; anchors.centerIn: parent; text: "Export .log"; color: Theme.textPrimary; font.pixelSize: 11 }
                        MouseArea { anchors.fill: parent; onClicked: diagBridge.exportLogs("log") }
                    }

                    Rectangle {
                        implicitWidth: cpLbl.implicitWidth + 20; height: 32; radius: Theme.radiusSmall; color: Theme.surfaceActive
                        Text { id: cpLbl; anchors.centerIn: parent; text: "Copy Summary"; color: Theme.textPrimary; font.pixelSize: 11 }
                        MouseArea { anchors.fill: parent; onClicked: diagBridge.copySummary() }
                    }

                    Rectangle {
                        implicitWidth: bugLbl.implicitWidth + 20; height: 32; radius: Theme.radiusSmall; color: Theme.accentColor
                        Text { id: bugLbl; anchors.centerIn: parent; text: "Save Bug Report"; color: "#FFFFFF"; font.pixelSize: 11; font.weight: Font.DemiBold }
                        MouseArea { anchors.fill: parent; onClicked: diagBridge.generateBugReport() }
                    }

                    Rectangle {
                        implicitWidth: srvLbl.implicitWidth + 20; height: 32; radius: Theme.radiusSmall
                        color: diagBridge.reportServerRunning ? "#EF4444" : Theme.surfaceActive
                        Text {
                            id: srvLbl
                            anchors.centerIn: parent
                            text: diagBridge.reportServerRunning ? "Stop Share (:8000)" : "Share Report (:8000)"
                            color: Theme.textPrimary; font.pixelSize: 11
                        }
                        MouseArea { anchors.fill: parent; onClicked: diagBridge.toggleReportServer() }
                    }
                }
            }
        }

        // Journald Log Viewer
        GlassSurface {
            Layout.fillWidth: true
            Layout.fillHeight: true
            cornerRadius: Theme.radiusMedium

            ListView {
                anchors.fill: parent
                anchors.margins: Theme.spaceSM
                spacing: 4
                clip: true
                model: diagBridge.logs

                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    implicitHeight: logRow.implicitHeight + 10
                    radius: 6
                    color: Theme.surfaceHover

                    RowLayout {
                        id: logRow
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.margins: 8
                        spacing: 10

                        Text { text: modelData.time; color: Theme.textMuted; font.pixelSize: 11; Layout.preferredWidth: 135 }
                        Text {
                            text: modelData.severity
                            color: win.severityColor(modelData.severity)
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            Layout.preferredWidth: 66
                        }
                        Text {
                            text: modelData.unit
                            color: Theme.accentColor
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            Layout.preferredWidth: 150
                        }
                        Text {
                            Layout.fillWidth: true
                            text: modelData.message
                            color: Theme.textPrimary
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }

        Text {
            text: win.statusText
            color: Theme.textSecondary
            font.pixelSize: 11
            visible: win.statusText.length > 0
        }
    }
}
