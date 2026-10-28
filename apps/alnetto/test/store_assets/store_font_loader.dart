import 'dart:io';

import 'package:flutter/services.dart';

/// Utility to load bundled fonts into Flutter test runner environment.
abstract final class StoreFontLoader {
  static bool _fontsLoaded = false;

  /// Loads all production fonts into the test runtime.
  static Future<void> loadFonts() async {
    if (_fontsLoaded) return;

    // 1. Plus Jakarta Sans fonts
    final fontWeights = [
      'PlusJakartaSans-Regular.ttf',
      'PlusJakartaSans-Medium.ttf',
      'PlusJakartaSans-SemiBold.ttf',
      'PlusJakartaSans-Bold.ttf',
    ];

    final plusJakartaLoader = FontLoader('PlusJakartaSans');
    for (final fontName in fontWeights) {
      final file = File('packages/alnetto_design_system/assets/fonts/$fontName');
      if (file.existsSync()) {
        plusJakartaLoader.addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
      }
    }
    await plusJakartaLoader.load();

    // 2. MaterialIcons
    final iconFile = _findMaterialIconsFont();
    if (iconFile != null && iconFile.existsSync()) {
      final materialLoader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(iconFile.readAsBytesSync().buffer)));
      await materialLoader.load();
    }

    _fontsLoaded = true;
  }

  static File? _findMaterialIconsFont() {
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    final localAppData = Platform.environment['LOCALAPPDATA'];

    final candidates = [
      if (flutterRoot != null)
        '$flutterRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
      if (flutterRoot != null)
        '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      if (localAppData != null)
        '$localAppData/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
      if (localAppData != null)
        '$localAppData/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ];

    for (final path in candidates) {
      final file = File(path);
      if (file.existsSync()) return file;
    }
    return null;
  }
}
