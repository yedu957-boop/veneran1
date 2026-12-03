import "dart:io";

import "package:flutter/material.dart";

import "../../foundation/appdata.dart";
import "../../foundation/widget_utils.dart";

/// Reader background presets.
///
/// The value is stored in [appdata.settings] under `readerThemePreset`.
class ReaderThemePresets {
  static const system = "system";
  static const black = "black";
  static const sepia = "sepia";
  static const green = "green";
  static const navy = "navy";

  static const Map<String, String> options = {
    system: "Follow theme",
    black: "OLED black",
    sepia: "Sepia paper",
    green: "Eye care green",
    navy: "Deep navy",
  };

  static String current() {
    var value = appdata.settings["readerThemePreset"]?.toString() ?? system;
    return options.containsKey(value) ? value : system;
  }
}

/// A custom background image for the reader (for example a frame exported from
/// Wallpaper Engine).
class ReaderBackgroundImage {
  static String get path =>
      appdata.settings["readerBackgroundPath"]?.toString() ?? "";

  static double get dim {
    var raw = appdata.settings["readerBackgroundDim"];
    if (raw is num) {
      return raw.toDouble().clamp(0.0, 0.95);
    }
    var parsed = double.tryParse(raw?.toString() ?? "");
    return (parsed ?? 0.45).clamp(0.0, 0.95);
  }

  static File? file() {
    var p = path;
    if (p.isEmpty) {
      return null;
    }
    var f = File(p);
    return f.existsSync() ? f : null;
  }
}

/// Overrides the surface colors of everything below it so that the reader can
/// be shown on a custom background without opaque children hiding it.
class ReaderTheme extends StatelessWidget {
  const ReaderTheme({super.key, required this.child});

  final Widget child;

  static Color? _surfaceOf(String preset) {
    switch (preset) {
      case ReaderThemePresets.black:
        return const Color(0xFF000000);
      case ReaderThemePresets.sepia:
        return const Color(0xFFF5ECD9);
      case ReaderThemePresets.green:
        return const Color(0xFFCCE8CF);
      case ReaderThemePresets.navy:
        return const Color(0xFF0E1622);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    var preset = ReaderThemePresets.current();
    var image = ReaderBackgroundImage.file();
    var surface = _surfaceOf(preset);
    var theme = Theme.of(context);
    if (surface == null && image == null) {
      return child;
    }
    var isLight = (surface ?? theme.colorScheme.surface).computeLuminance() > 0.5;
    var baseSurface = surface ?? theme.colorScheme.surface;
    var onSurface = isLight ? const Color(0xFF2A2320) : const Color(0xFFE6E9EF);
    var tint = isLight ? Colors.black : Colors.white;
    var scheme = theme.colorScheme.copyWith(
      surface: baseSurface,
      onSurface: onSurface,
      surfaceTint: baseSurface,
      surfaceContainerLowest: baseSurface,
      surfaceContainerLow: Color.lerp(baseSurface, tint, 0.04) ?? baseSurface,
      surfaceContainer: Color.lerp(baseSurface, tint, 0.06) ?? baseSurface,
      surfaceContainerHigh: Color.lerp(baseSurface, tint, 0.08) ?? baseSurface,
      surfaceContainerHighest:
          Color.lerp(baseSurface, tint, 0.12) ?? baseSurface,
      outlineVariant: Color.lerp(baseSurface, onSurface, 0.18) ?? baseSurface,
    );
    if (image != null) {
      scheme = scheme.copyWith(
        surface: Colors.transparent,
        surfaceContainerLowest: Colors.transparent,
        surfaceContainerLow: Colors.transparent,
        surfaceContainer: Colors.transparent,
        surfaceContainerHigh: Colors.transparent,
        surfaceContainerHighest: Colors.transparent,
      );
    }
    var themed = Theme(
      data: theme.copyWith(
        colorScheme: scheme,
        scaffoldBackgroundColor:
            image != null ? Colors.transparent : baseSurface,
      ),
      child: child,
    );
    if (image == null) {
      return themed;
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.file(
          image,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
        ColoredBox(color: Colors.black.toOpacity(ReaderBackgroundImage.dim)),
        themed,
      ],
    );
  }
}
