pragma Singleton
import QtQuick

QtObject {
    id: theme

    // Performance tiers: "full" | "reduced" | "performance"
    property string performanceMode: "full"
    property bool darkMode: true
    property color accentColor: "#3898FF"
    property color wallpaperTint: darkMode ? "#121824" : "#E8EEF7"

    readonly property bool blurEnabled: performanceMode === "full"
    readonly property bool shadowsEnabled: performanceMode !== "performance"
    readonly property bool animationsEnabled: performanceMode !== "performance"

    // Surface opacities tuned per performance mode for readability
    readonly property real glassAlpha: {
        if (performanceMode === "performance") return 0.96
        if (performanceMode === "reduced") return 0.88
        return darkMode ? 0.62 : 0.72
    }

    readonly property real elevatedAlpha: {
        if (performanceMode === "performance") return 0.98
        if (performanceMode === "reduced") return 0.92
        return darkMode ? 0.74 : 0.82
    }

    // Core surface colors
    readonly property color surfaceBase: Qt.rgba(
        wallpaperTint.r,
        wallpaperTint.g,
        wallpaperTint.b,
        glassAlpha
    )
    readonly property color surfaceElevated: Qt.rgba(
        darkMode ? 0.11 : 0.97,
        darkMode ? 0.14 : 0.98,
        darkMode ? 0.20 : 1.00,
        elevatedAlpha
    )
    readonly property color surfaceHover: darkMode
        ? Qt.rgba(1, 1, 1, 0.10)
        : Qt.rgba(0, 0, 0, 0.06)
    readonly property color surfaceActive: darkMode
        ? Qt.rgba(1, 1, 1, 0.16)
        : Qt.rgba(0, 0, 0, 0.10)

    // Specular rim & hairline borders (Liquid Glass reflection)
    readonly property color borderRim: darkMode
        ? Qt.rgba(1, 1, 1, 0.18)
        : Qt.rgba(1, 1, 1, 0.65)
    readonly property color borderSubtle: darkMode
        ? Qt.rgba(1, 1, 1, 0.08)
        : Qt.rgba(0, 0, 0, 0.08)

    // Typography
    readonly property string fontFamily: "Noto Sans"
    readonly property color textPrimary: darkMode ? "#F4F7FB" : "#12161F"
    readonly property color textSecondary: darkMode ? "#B6C0D1" : "#4D586B"
    readonly property color textMuted: darkMode ? "#7E8A9E" : "#7A869A"

    // Geometry & spacing
    readonly property int radiusSmall: 8
    readonly property int radiusMedium: 14
    readonly property int radiusLarge: 20
    readonly property int radiusPill: 999

    readonly property int spaceXS: 4
    readonly property int spaceSM: 8
    readonly property int spaceMD: 12
    readonly property int spaceLG: 18
    readonly property int spaceXL: 24

    // Motion
    readonly property int animFast: animationsEnabled ? 120 : 0
    readonly property int animNormal: animationsEnabled ? 220 : 0
    readonly property int animSlow: animationsEnabled ? 340 : 0
}
