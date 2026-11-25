/// Centralized application metadata and versioning information.
abstract final class AppInfo {
  /// The current semantic version of the AlNetto application.
  /// Must be kept strictly synchronized with `apps/alnetto/pubspec.yaml`
  /// by `tool/version_sync_tool.dart`.
  static const String version = '1.11.0';
}
