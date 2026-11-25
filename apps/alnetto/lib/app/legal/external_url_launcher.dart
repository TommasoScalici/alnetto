import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:url_launcher/url_launcher.dart';

/// Function signature matching `url_launcher`'s `launchUrl` mode parameter for testing.
typedef UrlLaunchCallback = Future<bool> Function(Uri uri, {required LaunchMode mode});

/// Abstraction for opening external HTTPS web pages from the presentation layer.
abstract interface class ExternalUrlLauncher {
  /// Attempts to open [uri] cleanly outside or inside an in-app browser tab.
  ///
  /// Returns `true` when handed off to a browser/custom tab, or `false` on error.
  Future<bool> openUrl(Uri uri);
}

/// Platform implementation of [ExternalUrlLauncher] backed by `url_launcher`.
///
/// Restricts launches to valid HTTPS URLs, tries Custom Tabs / SFSafariViewController
/// first (`LaunchMode.inAppBrowserView`), and falls back to the system browser
/// (`LaunchMode.externalApplication`) when in-app browser tabs are unavailable.
final class UrlLauncherExternalUrlLauncher implements ExternalUrlLauncher {
  /// Creates a [UrlLauncherExternalUrlLauncher].
  const UrlLauncherExternalUrlLauncher({@visibleForTesting this._launcher});

  final UrlLaunchCallback? _launcher;

  @override
  Future<bool> openUrl(Uri uri) async {
    if (uri.scheme.toLowerCase() != 'https' || uri.host.isEmpty) {
      return false;
    }

    Future<bool> invoke(LaunchMode mode) {
      final launcher = _launcher;
      if (launcher != null) {
        return launcher(uri, mode: mode);
      }
      return launchUrl(uri, mode: mode);
    }

    try {
      if (await invoke(LaunchMode.inAppBrowserView)) {
        return true;
      }
    } on Object {
      // Fall through to external application browser fallback.
    }

    try {
      return await invoke(LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}

/// In-memory fake implementation of [ExternalUrlLauncher] for tests and previews.
final class FakeExternalUrlLauncher implements ExternalUrlLauncher {
  /// Creates a [FakeExternalUrlLauncher].
  FakeExternalUrlLauncher({this.shouldSucceed = true});

  /// Whether calls to [openUrl] should report success.
  final bool shouldSucceed;

  final List<Uri> _openedUrls = <Uri>[];

  /// Chronological read-only list of URIs passed to [openUrl].
  List<Uri> get openedUrls => List.unmodifiable(_openedUrls);

  @override
  Future<bool> openUrl(Uri uri) async {
    _openedUrls.add(uri);
    return shouldSucceed;
  }
}
