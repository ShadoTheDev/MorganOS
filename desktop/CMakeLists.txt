cmake_minimum_required(VERSION 3.22)
project(morganos-desktop VERSION 0.2.0 LANGUAGES NONE)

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
    shell/ShellPreview.qml
    DESTINATION "${CMAKE_INSTALL_DATADIR}/morganos/shell"
)

install(FILES
    kwin/kwinrc
    kwin/kdeglobals
    DESTINATION "${CMAKE_INSTALL_SYSCONFDIR}/xdg"
)
