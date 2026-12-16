import 'dart:io';
import 'dart:ui' as ui;

import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'src/domain/store_asset_dimensions.dart';

/// Helper to render and capture Store Asset widgets into PNG files during tests.
abstract final class StoreAssetCaptureHelper {
  /// Renders [widget] with exact [assetType] dimensions and writes PNG to [targetPath].
  static Future<File> captureAndSave({
    required WidgetTester tester,
    required Widget widget,
    required StoreAssetType assetType,
    required Locale locale,
    required String targetPath,
    bool isDark = false,
    Future<void> Function(WidgetTester tester)? onAfterPump,
  }) async {
    final targetSize = Size(assetType.width.toDouble(), assetType.height.toDouble());
    tester.view.physicalSize = targetSize;
    tester.view.devicePixelRatio = 1.0;

    final repaintKey = GlobalKey();
    final previousDisableShadows = debugDisableShadows;
    debugDisableShadows = false;

    try {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: isDark ? AppTheme.dark : AppTheme.light,
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            backgroundColor: Colors.transparent,
            body: RepaintBoundary(key: repaintKey, child: widget),
          ),
        ),
      );

      await tester.pumpAndSettle();
      if (onAfterPump != null) {
        await onAfterPump(tester);
        await tester.pumpAndSettle();
      }

      final boundary = repaintKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await tester.runAsync(boundary.toImage);
      final byteData = await tester.runAsync(
        () => image!.toByteData(format: ui.ImageByteFormat.png),
      );

      final pngBytes = byteData!.buffer.asUint8List();
      final outputFile = File(targetPath);
      outputFile.parent.createSync(recursive: true);
      outputFile.writeAsBytesSync(pngBytes);

      return outputFile;
    } finally {
      debugDisableShadows = previousDisableShadows;
    }
  }
}
