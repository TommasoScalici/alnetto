import 'dart:io';

import 'package:flutter/services.dart';

/// Utility to load production fonts and icons into Flutter test runner environment.
abstract final class StoreFontLoader {
  static bool _fontsLoaded = false;

  /// Loads all production fonts and icon packages into the test runtime.
  static Future<void> loadFonts() async {
    if (_fontsLoaded) return;

    await _loadPlusJakartaSans();
    await _loadMaterialIcons();
    await _loadFontAwesomeIcons();

    _fontsLoaded = true;
  }

  static Future<void> _loadPlusJakartaSans() async {
    final fontWeights = [
      'PlusJakartaSans-Regular.ttf',
      'PlusJakartaSans-Medium.ttf',
      'PlusJakartaSans-SemiBold.ttf',
      'PlusJakartaSans-Bold.ttf',
    ];

    final packageLoader = FontLoader('packages/alnetto_design_system/PlusJakartaSans');
    final plainLoader = FontLoader('PlusJakartaSans');

    for (final fontName in fontWeights) {
      final file = _resolveFontFile([
        'packages/alnetto_design_system/assets/fonts/$fontName',
        '../../packages/alnetto_design_system/assets/fonts/$fontName',
        '../packages/alnetto_design_system/assets/fonts/$fontName',
      ]);

      if (file != null && file.existsSync()) {
        final bytes = file.readAsBytesSync();
        packageLoader.addFont(Future.value(ByteData.view(bytes.buffer)));
        plainLoader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
    }

    await packageLoader.load();
    await plainLoader.load();
  }

  static Future<void> _loadMaterialIcons() async {
    final iconFile = _findMaterialIconsFont();
    if (iconFile != null && iconFile.existsSync()) {
      final materialLoader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(iconFile.readAsBytesSync().buffer)));
      await materialLoader.load();
    }
  }

  static Future<void> _loadFontAwesomeIcons() async {
    final brandsFile = _findFontAwesomeFont('Font-Awesome-7-Brands-Regular-400.otf');
    if (brandsFile != null && brandsFile.existsSync()) {
      final bytes = brandsFile.readAsBytesSync();
      final pLoader = FontLoader('packages/font_awesome_flutter/FontAwesomeBrands')
        ..addFont(Future.value(ByteData.view(bytes.buffer)));
      final plainLoader = FontLoader('FontAwesomeBrands')
        ..addFont(Future.value(ByteData.view(bytes.buffer)));
      await pLoader.load();
      await plainLoader.load();
    }

    final solidFile = _findFontAwesomeFont('Font-Awesome-7-Free-Solid-900.otf');
    if (solidFile != null && solidFile.existsSync()) {
      final bytes = solidFile.readAsBytesSync();
      final pLoader = FontLoader('packages/font_awesome_flutter/FontAwesomeSolid')
        ..addFont(Future.value(ByteData.view(bytes.buffer)));
      final plainLoader = FontLoader('FontAwesomeSolid')
        ..addFont(Future.value(ByteData.view(bytes.buffer)));
      await pLoader.load();
      await plainLoader.load();
    }

    final regularFile = _findFontAwesomeFont('Font-Awesome-7-Free-Regular-400.otf');
    if (regularFile != null && regularFile.existsSync()) {
      final bytes = regularFile.readAsBytesSync();
      final pLoader = FontLoader('packages/font_awesome_flutter/FontAwesomeRegular')
        ..addFont(Future.value(ByteData.view(bytes.buffer)));
      final plainLoader = FontLoader('FontAwesomeRegular')
        ..addFont(Future.value(ByteData.view(bytes.buffer)));
      await pLoader.load();
      await plainLoader.load();
    }
  }

  static File? _resolveFontFile(List<String> candidates) {
    for (final path in candidates) {
      final file = File(path);
      if (file.existsSync()) return file;
    }
    return null;
  }

  static File? _findMaterialIconsFont() {
    // 1. Resolve from current test executable location (e.g. flutter_tester.exe / dart.exe)
    final execFile = File(Platform.resolvedExecutable);
    Directory? current = execFile.parent;
    for (var i = 0; i < 6; i++) {
      if (current == null) break;
      final candidate1 = File('${current.path}/material_fonts/materialicons-regular.otf');
      if (candidate1.existsSync()) return candidate1;
      final candidate2 = File('${current.path}/material_fonts/MaterialIcons-Regular.otf');
      if (candidate2.existsSync()) return candidate2;
      final candidate3 = File('${current.path}/artifacts/material_fonts/materialicons-regular.otf');
      if (candidate3.existsSync()) return candidate3;
      final candidate4 = File('${current.path}/artifacts/material_fonts/MaterialIcons-Regular.otf');
      if (candidate4.existsSync()) return candidate4;
      current = current.parent;
    }

    // 2. Resolve from environment variables
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    final localAppData = Platform.environment['LOCALAPPDATA'];
    final home = Platform.environment['HOME'];

    final candidates = [
      if (flutterRoot != null)
        '$flutterRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
      if (flutterRoot != null)
        '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      if (localAppData != null)
        '$localAppData/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
      if (localAppData != null)
        '$localAppData/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      if (home != null)
        '$home/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
      if (home != null)
        '$home/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ];

    for (final path in candidates) {
      final file = File(path);
      if (file.existsSync()) return file;
    }
    return null;
  }

  static File? _findFontAwesomeFont(String fileName) {
    final pubCacheRoots = [
      if (Platform.environment['PUB_CACHE'] != null)
        Directory('${Platform.environment['PUB_CACHE']}/hosted/pub.dev'),
      if (Platform.environment['LOCALAPPDATA'] != null)
        Directory('${Platform.environment['LOCALAPPDATA']}/Pub/Cache/hosted/pub.dev'),
      if (Platform.environment['HOME'] != null)
        Directory('${Platform.environment['HOME']}/.pub-cache/hosted/pub.dev'),
    ];

    for (final root in pubCacheRoots) {
      if (!root.existsSync()) continue;
      try {
        for (final entry in root.listSync()) {
          if (entry.path.contains('font_awesome_flutter')) {
            final fontFile = File('${entry.path}/lib/fonts/$fileName');
            if (fontFile.existsSync()) return fontFile;
          }
        }
      } on Object {
        // Continue searching other candidates
      }
    }
    return null;
  }
}
