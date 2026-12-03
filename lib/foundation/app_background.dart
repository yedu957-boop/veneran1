import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'appdata.dart';

/// Settings keys used by the app wide background image.
/// They live in [appdata.settings] so they are exported together with the
/// backup, and are only read here.
const String appBackgroundPathKey = 'appBackgroundPath';
const String appBackgroundDimKey = 'appBackgroundDim';
const String appBackgroundBlurKey = 'appBackgroundBlur';

String appBackgroundPath() =>
    appdata.settings[appBackgroundPathKey]?.toString() ?? '';

double appBackgroundDim() =>
    double.tryParse(appdata.settings[appBackgroundDimKey]?.toString() ?? '') ??
    0.45;

double appBackgroundBlur() =>
    double.tryParse(
        appdata.settings[appBackgroundBlurKey]?.toString() ?? '') ??
    0;

/// Whether a usable background image is configured.
bool hasAppBackground() {
  var path = appBackgroundPath();
  if (path.isEmpty) {
    return false;
  }
  try {
    return File(path).existsSync();
  } catch (_) {
    return false;
  }
}

/// Paints [child] on top of the configured background image.
///
/// Scaffolds are made transparent from `main.dart` while a background image is
/// set, so the image is visible behind every page. When nothing is configured
/// this widget is a no-op, which keeps the default look untouched.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!hasAppBackground()) {
      return child;
    }
    var file = File(appBackgroundPath());
    Widget image = Image.file(
      file,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );
    var blur = appBackgroundBlur();
    if (blur > 0) {
      image = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: image,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        ColoredBox(color: Colors.black.withValues(alpha: appBackgroundDim())),
        child,
      ],
    );
  }
}
