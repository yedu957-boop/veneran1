part of 'settings_page.dart';

class AppearanceSettings extends StatefulWidget {
  const AppearanceSettings({super.key});

  @override
  State<AppearanceSettings> createState() => _AppearanceSettingsState();
}

class _AppearanceSettingsState extends State<AppearanceSettings> {
  String get _backgroundPath =>
      appdata.settings['appBackgroundPath']?.toString() ?? '';

  Future<void> pickBackgroundImage() async {
    var result = await selectFile(ext: ["jpg", "jpeg", "png", "webp", "gif"]);
    if (result == null) {
      return;
    }
    var ext = result.path.split(".").last.toLowerCase();
    var target = File("${App.dataPath}/app_background.$ext");
    await File(result.path).copy(target.path);
    appdata.settings["appBackgroundPath"] = target.path;
    appdata.saveData();
    setState(() {});
    App.forceRebuild();
  }

  void clearBackgroundImage() {
    appdata.settings["appBackgroundPath"] = "";
    appdata.saveData();
    setState(() {});
    App.forceRebuild();
  }

  @override
  Widget build(BuildContext context) {
    var hasBackground = _backgroundPath.isNotEmpty;
    return SmoothCustomScrollView(
      slivers: [
        SliverAppbar(title: Text("Appearance".tl)),
        SelectSetting(
          title: "Theme Mode".tl,
          settingKey: "theme_mode",
          optionTranslation: {
            "system": "System".tl,
            "light": "Light".tl,
            "dark": "Dark".tl,
          },
          onChanged: () async {
            App.forceRebuild();
          },
        ).toSliver(),
        SelectSetting(
          title: "Theme Color".tl,
          settingKey: "color",
          optionTranslation: {
            "system": "System".tl,
            "red": "Red".tl,
            "pink": "Pink".tl,
            "purple": "Purple".tl,
            "green": "Green".tl,
            "orange": "Orange".tl,
            "blue": "Blue".tl,
          },
          onChanged: () async {
            await App.init();
            App.forceRebuild();
          },
        ).toSliver(),
        ListTile(
          title: Text("Background image".tl),
          subtitle: Text(
            hasBackground
                ? _backgroundPath.split(Platform.pathSeparator).last
                : "None".tl,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Button.icon(
                icon: const Icon(Icons.image_outlined),
                size: 20,
                onPressed: pickBackgroundImage,
              ),
              Button.icon(
                icon: const Icon(Icons.close),
                size: 20,
                onPressed: clearBackgroundImage,
              ),
            ],
          ),
        ).toSliver(),
        SliverAnimatedVisibility(
          visible: hasBackground,
          child: SelectSetting(
            title: "Background dimming".tl,
            settingKey: "appBackgroundDim",
            optionTranslation: {
              "0.2": "Light".tl,
              "0.45": "Medium".tl,
              "0.75": "Strong".tl,
            },
            onChanged: () {
              App.forceRebuild();
            },
          ),
        ),
        SliverAnimatedVisibility(
          visible: hasBackground,
          child: SelectSetting(
            title: "Background blur".tl,
            settingKey: "appBackgroundBlur",
            optionTranslation: {
              "0": "None".tl,
              "4": "Light".tl,
              "10": "Strong".tl,
            },
            onChanged: () {
              App.forceRebuild();
            },
          ),
        ),
      ],
    );
  }
}
