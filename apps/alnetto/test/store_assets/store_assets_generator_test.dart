@Tags(['store-assets'])
library;

import 'package:alnetto/features/store_assets/domain/store_asset_dimensions.dart';
import 'package:alnetto/features/store_assets/presentation/widgets/store_app_icon.dart';
import 'package:alnetto/features/store_assets/presentation/widgets/store_feature_banner.dart';
import 'package:alnetto/features/store_assets/presentation/widgets/store_screenshot_frame.dart';
import 'package:alnetto/features/store_assets/store_slide_registry.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'store_asset_capture_helper.dart';
import 'store_font_loader.dart';

void main() {
  setUpAll(() async {
    await StoreFontLoader.loadFonts();
  });

  group('Store Assets Generator Pipeline', () {
    const localeConfigs = [
      (locale: Locale('it'), folder: 'it-IT'),
      (locale: Locale('en'), folder: 'en-US'),
    ];

    for (final config in localeConfigs) {
      final locale = config.locale;
      final folder = config.folder;
      final l10n = lookupAppLocalizations(locale);

      testWidgets('generates Feature Graphic and App Icon for $folder', (tester) async {
        // 1. Feature Graphic (1024x500)
        final bannerPath = 'apps/alnetto/distribution/play_store/$folder/images/featureGraphic.png';
        final bannerFile = await StoreAssetCaptureHelper.captureAndSave(
          tester: tester,
          widget: StoreFeatureBanner(l10n: l10n),
          assetType: StoreAssetType.featureGraphic,
          locale: locale,
          targetPath: bannerPath,
        );

        expect(bannerFile.existsSync(), isTrue);
        final bannerBytes = bannerFile.readAsBytesSync();
        expect(bannerBytes.length, greaterThan(15000));
        expect(_extractPngWidth(bannerBytes), equals(1024));
        expect(_extractPngHeight(bannerBytes), equals(500));

        // 2. High-Res App Icon (512x512)
        final iconPath = 'apps/alnetto/distribution/play_store/$folder/images/icon.png';
        final iconFile = await StoreAssetCaptureHelper.captureAndSave(
          tester: tester,
          widget: const StoreAppIcon(),
          assetType: StoreAssetType.appIcon,
          locale: locale,
          targetPath: iconPath,
        );

        expect(iconFile.existsSync(), isTrue);
        final iconBytes = iconFile.readAsBytesSync();
        expect(iconBytes.length, greaterThan(5000));
        expect(_extractPngWidth(iconBytes), equals(512));
        expect(_extractPngHeight(iconBytes), equals(512));
      });

      testWidgets('generates 5 Phone Screenshots (1080x1920) for $folder', (tester) async {
        for (final slide in StoreSlideRegistry.allSlides) {
          final targetPath =
              'apps/alnetto/distribution/play_store/$folder/images/phoneScreenshots/${slide.id}.png';

          final file = await StoreAssetCaptureHelper.captureAndSave(
            tester: tester,
            widget: StoreScreenshotFrame(
              spec: slide,
              assetType: StoreAssetType.phoneScreenshot,
              l10n: l10n,
            ),
            assetType: StoreAssetType.phoneScreenshot,
            locale: locale,
            targetPath: targetPath,
            isDark: slide.isDark,
          );

          expect(file.existsSync(), isTrue);
          final bytes = file.readAsBytesSync();
          expect(bytes.length, greaterThan(20000));
          expect(_extractPngWidth(bytes), equals(1080));
          expect(_extractPngHeight(bytes), equals(1920));
        }
      });

      testWidgets('generates 5 Tablet 7-inch Screenshots (1200x1920) for $folder', (tester) async {
        for (final slide in StoreSlideRegistry.allSlides) {
          final targetPath =
              'apps/alnetto/distribution/play_store/$folder/images/sevenInchScreenshots/${slide.id}.png';

          final file = await StoreAssetCaptureHelper.captureAndSave(
            tester: tester,
            widget: StoreScreenshotFrame(
              spec: slide,
              assetType: StoreAssetType.sevenInchScreenshot,
              l10n: l10n,
            ),
            assetType: StoreAssetType.sevenInchScreenshot,
            locale: locale,
            targetPath: targetPath,
            isDark: slide.isDark,
          );

          expect(file.existsSync(), isTrue);
          final bytes = file.readAsBytesSync();
          expect(bytes.length, greaterThan(20000));
          expect(_extractPngWidth(bytes), equals(1200));
          expect(_extractPngHeight(bytes), equals(1920));
        }
      });

      testWidgets('generates 5 Tablet 10-inch Screenshots (1600x2560) for $folder', (tester) async {
        for (final slide in StoreSlideRegistry.allSlides) {
          final targetPath =
              'apps/alnetto/distribution/play_store/$folder/images/tenInchScreenshots/${slide.id}.png';

          final file = await StoreAssetCaptureHelper.captureAndSave(
            tester: tester,
            widget: StoreScreenshotFrame(
              spec: slide,
              assetType: StoreAssetType.tenInchScreenshot,
              l10n: l10n,
            ),
            assetType: StoreAssetType.tenInchScreenshot,
            locale: locale,
            targetPath: targetPath,
            isDark: slide.isDark,
          );

          expect(file.existsSync(), isTrue);
          final bytes = file.readAsBytesSync();
          expect(bytes.length, greaterThan(25000));
          expect(_extractPngWidth(bytes), equals(1600));
          expect(_extractPngHeight(bytes), equals(2560));
        }
      });
    }
  });
}

int _extractPngWidth(List<int> bytes) {
  return bytes.sublist(16, 20).fold(0, (prev, elem) => (prev << 8) + elem);
}

int _extractPngHeight(List<int> bytes) {
  return bytes.sublist(20, 24).fold(0, (prev, elem) => (prev << 8) + elem);
}
