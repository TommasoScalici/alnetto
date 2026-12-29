import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

/// Cross-platform loader for production fonts and icon packages in headless Flutter tests.
abstract final class StoreFontLoader {
  static bool _fontsLoaded = false;

  /// Resolves the root directory of the Dart Pub Workspace by walking up from
  /// [Directory.current] until both `pubspec.yaml` and `packages/alnetto_design_system` exist.
  static Directory resolveWorkspaceRoot() {
    var current = Directory.current.absolute;
    for (var i = 0; i < 6; i++) {
      final rootPubspec = File(p.join(current.path, 'pubspec.yaml'));
      final designSystemDir = Directory(p.join(current.path, 'packages', 'alnetto_design_system'));
      if (rootPubspec.existsSync() && designSystemDir.existsSync()) {
        return current;
      }
      final parent = current.parent;
      if (parent.path == current.path) {
        break;
      }
      current = parent;
    }
    return Directory.current.absolute;
  }

  /// Loads all production fonts and icon packages into the test runtime.
  static Future<void> loadFonts() async {
    if (_fontsLoaded) return;

    final workspaceRoot = resolveWorkspaceRoot();
    await _loadPlusJakartaSans(workspaceRoot);
    await _loadMaterialIcons();
    await _loadFontAwesomeIcons(workspaceRoot);

    _fontsLoaded = true;
  }

  static Future<void> _loadPlusJakartaSans(Directory workspaceRoot) async {
    const fontWeights = [
      'PlusJakartaSans-Regular.ttf',
      'PlusJakartaSans-Medium.ttf',
      'PlusJakartaSans-SemiBold.ttf',
      'PlusJakartaSans-Bold.ttf',
    ];

    final packageDir = Directory(p.join(workspaceRoot.path, 'packages', 'alnetto_design_system'));
    final resolvedPackageDir = packageDir.existsSync()
        ? packageDir
        : _findPackageDirFromConfig(workspaceRoot, 'alnetto_design_system');

    final loadedBytes = <ByteData>[];
    if (resolvedPackageDir != null) {
      for (final fontName in fontWeights) {
        final file = File(p.join(resolvedPackageDir.path, 'assets', 'fonts', fontName));
        if (file.existsSync()) {
          final bytes = await file.readAsBytes();
          loadedBytes.add(ByteData.sublistView(bytes));
        }
      }
    }

    if (loadedBytes.isEmpty) {
      throw StateError(
        'No bundled PlusJakartaSans font files found under '
        '${resolvedPackageDir?.path ?? workspaceRoot.path}.',
      );
    }

    for (final family in const [
      'packages/alnetto_design_system/PlusJakartaSans',
      'PlusJakartaSans',
    ]) {
      final loader = FontLoader(family);
      for (final data in loadedBytes) {
        loader.addFont(Future.syncValue(data));
      }
      await loader.load();
    }
  }

  static Future<void> _loadMaterialIcons() async {
    final iconFile = _findMaterialIconsFont();
    if (iconFile == null) return;

    final data = ByteData.sublistView(await iconFile.readAsBytes());
    for (final family in const ['MaterialIcons', 'packages/flutter/MaterialIcons']) {
      final loader = FontLoader(family)..addFont(Future.syncValue(data));
      await loader.load();
    }
  }

  static Future<void> _loadFontAwesomeIcons(Directory workspaceRoot) async {
    final packageDir =
        _findPackageDirFromConfig(workspaceRoot, 'font_awesome_flutter') ??
        _findHostedPackageDir('font_awesome_flutter');
    if (packageDir == null) return;

    const fontSpecs = [
      (fileName: 'Font-Awesome-7-Brands-Regular-400.otf', family: 'FontAwesomeBrands'),
      (fileName: 'Font-Awesome-7-Free-Solid-900.otf', family: 'FontAwesomeSolid'),
      (fileName: 'Font-Awesome-7-Free-Regular-400.otf', family: 'FontAwesomeRegular'),
    ];

    for (final spec in fontSpecs) {
      final fontFile = File(p.join(packageDir.path, 'lib', 'fonts', spec.fileName));
      if (!fontFile.existsSync()) continue;

      final data = ByteData.sublistView(await fontFile.readAsBytes());
      for (final family in ['packages/font_awesome_flutter/${spec.family}', spec.family]) {
        final loader = FontLoader(family)..addFont(Future.syncValue(data));
        await loader.load();
      }
    }
  }

  static File? _findMaterialIconsFont() {
    const fileNames = ['materialicons-regular.otf', 'MaterialIcons-Regular.otf'];

    // 1. Walk up from the running test executable (e.g. flutter_tester / dart).
    var current = File(Platform.resolvedExecutable).parent;
    for (var i = 0; i < 6; i++) {
      for (final name in fileNames) {
        final candidates = [
          p.join(current.path, 'material_fonts', name),
          p.join(current.path, 'artifacts', 'material_fonts', name),
          p.join(current.path, 'bin', 'cache', 'artifacts', 'material_fonts', name),
        ];
        for (final path in candidates) {
          final file = File(path);
          if (file.existsSync()) return file;
        }
      }
      final parent = current.parent;
      if (parent.path == current.path) break;
      current = parent;
    }

    // 2. Check FLUTTER_ROOT, PATH, and standard SDK install locations.
    final candidateRoots = <String>[];
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot != null && flutterRoot.isNotEmpty) {
      candidateRoots.add(flutterRoot);
    }

    final pathEnv = Platform.environment['PATH'] ?? '';
    final separator = Platform.isWindows ? ';' : ':';
    for (final rawDir in pathEnv.split(separator)) {
      if (rawDir.isEmpty) continue;
      final cleanDir = rawDir.replaceAll('"', '');
      final flutterExe = File(p.join(cleanDir, Platform.isWindows ? 'flutter.bat' : 'flutter'));
      if (flutterExe.existsSync()) {
        final resolvedExe = File(flutterExe.resolveSymbolicLinksSync());
        candidateRoots.add(resolvedExe.parent.parent.path);
      }
    }

    final localAppData = Platform.environment['LOCALAPPDATA'];
    if (localAppData != null && localAppData.isNotEmpty) {
      candidateRoots.add(p.join(localAppData, 'flutter'));
    }
    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      candidateRoots.add(p.join(home, 'flutter'));
    }

    for (final root in candidateRoots) {
      for (final name in fileNames) {
        final file = File(p.join(root, 'bin', 'cache', 'artifacts', 'material_fonts', name));
        if (file.existsSync()) return file;
      }
    }

    return null;
  }

  static Directory? _findPackageDirFromConfig(Directory workspaceRoot, String packageName) {
    final dartToolDir = p.join(workspaceRoot.path, '.dart_tool');
    final packageConfigFile = File(p.join(dartToolDir, 'package_config.json'));
    if (!packageConfigFile.existsSync()) return null;

    try {
      final decoded = jsonDecode(packageConfigFile.readAsStringSync());
      if (decoded is! Map<String, Object?>) return null;
      final packages = decoded['packages'];
      if (packages is! List<Object?>) return null;

      for (final entry in packages) {
        if (entry is! Map<String, Object?>) continue;
        if (entry['name'] != packageName) continue;
        final rootUri = entry['rootUri'];
        if (rootUri is! String || rootUri.isEmpty) continue;
        final normalizedUri = rootUri.endsWith('/') ? rootUri : '$rootUri/';
        final resolvedPath = Uri.directory(dartToolDir).resolve(normalizedUri).toFilePath();
        final dir = Directory(resolvedPath);
        if (dir.existsSync()) return dir;
      }
    } on Object {
      // Fall back to PUB_CACHE lookup.
    }
    return null;
  }

  static Directory? _findHostedPackageDir(String packageName) {
    final cacheRoots = <String>[
      if (Platform.environment['PUB_CACHE'] case final String pubCache when pubCache.isNotEmpty)
        pubCache,
      if (Platform.environment['LOCALAPPDATA'] case final String localAppData
          when localAppData.isNotEmpty)
        p.join(localAppData, 'Pub', 'Cache'),
      if (Platform.environment['USERPROFILE'] case final String userProfile
          when userProfile.isNotEmpty)
        p.join(userProfile, '.pub-cache'),
      if (Platform.environment['HOME'] case final String home when home.isNotEmpty)
        p.join(home, '.pub-cache'),
    ];

    for (final cacheRoot in cacheRoots) {
      final hostedDir = Directory(p.join(cacheRoot, 'hosted', 'pub.dev'));
      if (!hostedDir.existsSync()) continue;
      try {
        for (final entity in hostedDir.listSync()) {
          if (entity is Directory && p.basename(entity.path).startsWith('$packageName-')) {
            return entity;
          }
        }
      } on Object {
        // Continue searching remaining cache locations.
      }
    }

    return null;
  }
}
