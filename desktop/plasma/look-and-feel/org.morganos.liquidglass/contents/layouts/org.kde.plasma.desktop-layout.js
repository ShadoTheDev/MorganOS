// MorganOS Liquid Glass Plasma 6 Desktop Layout
// Windows 11-inspired floating centered taskbar + desktop Calendar & Tasks widgets

var panel = new Panel();
panel.location = "bottom";
panel.height = 52;
panel.floating = true;
panel.hiding = "none";

panel.addWidget("org.kde.plasma.panelspacer");

var kickoff = panel.addWidget("org.kde.plasma.kickoff");
kickoff.currentConfigGroup = ["General"];
kickoff.writeConfig("icon", "start-here-kde-symbolic");

var taskManager = panel.addWidget("org.kde.plasma.icontasks");
taskManager.currentConfigGroup = ["General"];
taskManager.writeConfig("launchers", [
    "applications:org.kde.dolphin.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:morganos-app-manager.desktop",
    "applications:morganos-diagnostics.desktop",
    "applications:morganos-settings.desktop",
    "applications:morganos-system-update.desktop"
]);

panel.addWidget("org.kde.plasma.panelspacer");

var tray = panel.addWidget("org.kde.plasma.systemtray");
var clock = panel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);

var desktopsArray = desktopsForActivity(currentActivity());
for (var i = 0; i < desktopsArray.length; i++) {
    var d = desktopsArray[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "/usr/share/wallpapers/MorganOSGlass/contents/images/1920x1080.svg");

    if (i === 0) {
        var geom = screenGeometry(d.screen);
        var screenW = (geom && geom.width > 400) ? geom.width : 1280;
        var widgetX = screenW - 328;

        d.addWidget("org.morganos.controlcenter", screenW - 72, 24, 48, 48);
        d.addWidget("org.morganos.calendar", widgetX, 88, 300, 300);
        d.addWidget("org.morganos.tasks", widgetX, 404, 300, 300);
    }
}
