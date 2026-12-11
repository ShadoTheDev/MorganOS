cmake_minimum_required(VERSION 3.22)
project(morganos-desktop VERSION 0.2.2 LANGUAGES NONE)

include(GNUInstallDirs)

set(MORGANOS_QML_INSTALL_DIR "${CMAKE_INSTALL_LIBDIR}/qt6/qml/MorganOS/LiquidGlass"
    CACHE PATH "Install directory for MorganOS.LiquidGlass QML module")

install(FILES
    theme/MorganOS/LiquidGlass/qmldir
    theme/MorganOS/LiquidGlass/Theme.qml
    theme/MorganOS/LiquidGlass/GlassSurface.qml
    DESTINATION "${MORGANOS_QML_INSTALL_DIR}"
)

install(FILES
    shell/Taskbar.qml
    shell/StartMenu.qml
    shell/ControlCenter.qml
    shell/NotificationCenter.qml
    shell/LockScreen.qml
    shell/WindowSwitcher.qml
    shell/ShellPreview.qml
    DESTINATION "${CMAKE_INSTALL_DATADIR}/morganos/shell"
)

install(FILES
    shell/morganos-shell-preview.desktop
    DESTINATION "${CMAKE_INSTALL_DATADIR}/applications"
)

install(DIRECTORY sddm/morganos-glass
    DESTINATION "${CMAKE_INSTALL_DATADIR}/sddm/themes"
)

install(DIRECTORY plasma/look-and-feel/org.morganos.liquidglass
    DESTINATION "${CMAKE_INSTALL_DATADIR}/plasma/look-and-feel"
)

install(DIRECTORY plasma/desktoptheme/morganos-glass
    DESTINATION "${CMAKE_INSTALL_DATADIR}/plasma/desktoptheme"
)

install(DIRECTORY
    plasma/plasmoids/org.morganos.calendar
    plasma/plasmoids/org.morganos.tasks
    plasma/plasmoids/org.morganos.controlcenter
    DESTINATION "${CMAKE_INSTALL_DATADIR}/plasma/plasmoids"
)

install(FILES wallpaper/morganos-glass.svg
    DESTINATION "${CMAKE_INSTALL_DATADIR}/wallpapers/MorganOSGlass/contents/images"
    RENAME "1920x1080.svg"
)

install(FILES
    konsole/MorganOSGlass.profile
    konsole/MorganOSGlass.colorscheme
    DESTINATION "${CMAKE_INSTALL_DATADIR}/konsole"
)

install(FILES
    kwin/kwinrc
    kwin/kdeglobals
    DESTINATION "${CMAKE_INSTALL_SYSCONFDIR}/xdg"
)
