// MorganOS Liquid Glass Plasma 6 Desktop Layout
// Windows 11-inspired floating centered taskbar + desktop Calendar & Tasks widgets

var desktopsArray = desktopsForActivity(currentActivity());
for (var i = 0; i < desktopsArray.length; i++) {
    var d = desktopsArray[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "/usr/share/wallpapers/MorganOSGlass/contents/images/1920x1080.svg");

    if (i === 0) {
        var cal = d.addWidget("org.morganos.calendar");
        cal.geometry = Qt.rect(36, 36, 300, 320);

        var tasks = d.addWidget("org.morganos.tasks");
        tasks.geometry = Qt.rect(36, 376, 300, 320);
    }
}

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
