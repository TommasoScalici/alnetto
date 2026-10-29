import 'dart:ui';

/// Target device form factor and graphic asset types required by Google Play Console.
enum StoreAssetType {
  /// Smartphone screenshot: 1080 x 1920 px (9:16 portrait Full HD).
  phoneScreenshot(width: 1080, height: 1920, folderName: 'phoneScreenshots'),

  /// 7-inch tablet screenshot: 1200 x 1920 px (16:10 portrait).
  sevenInchScreenshot(width: 1200, height: 1920, folderName: 'sevenInchScreenshots'),

  /// 10-inch tablet screenshot: 1600 x 2560 px (16:10 portrait).
  tenInchScreenshot(width: 1600, height: 2560, folderName: 'tenInchScreenshots'),

  /// Promotional Feature Graphic banner: 1024 x 500 px.
  featureGraphic(width: 1024, height: 500, folderName: ''),

  /// High-resolution app icon: 512 x 512 px.
  appIcon(width: 512, height: 512, folderName: '');

  StoreAssetType({required this.width, required this.height, required this.folderName});

  /// Target canvas pixel width.
  final int width;

  /// Target canvas pixel height.
  final int height;

  /// Subfolder name under `images/` in standard Fastlane metadata structure.
  final String folderName;

  /// Flutter logical size matching physical dimensions.
  Size get size => Size(width.toDouble(), height.toDouble());

  /// Aspect ratio (width / height).
  double get aspectRatio => width / height;
}
