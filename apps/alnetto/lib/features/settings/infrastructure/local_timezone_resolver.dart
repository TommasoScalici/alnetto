import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Callback signature loading the active platform IANA timezone identifier.
typedef PlatformTimezoneLoader = Future<String?> Function();

/// Configures `timezone`'s global `tz.local` location using native platform metadata.
final class LocalTimezoneResolver {
  /// Creates a [LocalTimezoneResolver] backed by Android `TimeZone.getDefault().id`
  /// unless overridden by `platformTimezoneLoader`.
  const LocalTimezoneResolver({this._platformTimezoneLoader});

  static const MethodChannel _channel = MethodChannel('dev.tommasoscalici.alnetto/timezone');

  final PlatformTimezoneLoader? _platformTimezoneLoader;

  static Future<String?> _defaultPlatformTimezoneLoader() async {
    try {
      return await _channel.invokeMethod<String>('getLocalTimezone');
    } on Object {
      return null;
    }
  }

  Future<String?> _loadPlatformTimezone() async {
    try {
      return await (_platformTimezoneLoader ?? _defaultPlatformTimezoneLoader)();
    } on Object {
      return null;
    }
  }

  /// Initializes timezone definitions and updates `tz.local` to the device's local zone.
  Future<tz.Location> configureLocalTimezone({Clock clock = const SystemClock()}) async {
    tz.initializeTimeZones();

    final rawName = await _loadPlatformTimezone();
    final trimmed = rawName?.trim();
    if (trimmed != null &&
        trimmed.isNotEmpty &&
        tz.timeZoneDatabase.locations.containsKey(trimmed)) {
      final location = tz.getLocation(trimmed);
      tz.setLocalLocation(location);
      return location;
    }

    final now = clock.now();
    if (tz.timeZoneDatabase.locations.containsKey(now.timeZoneName)) {
      final location = tz.getLocation(now.timeZoneName);
      tz.setLocalLocation(location);
      return location;
    }

    if (!now.isUtc) {
      if (now.timeZoneOffset == Duration.zero) {
        tz.setLocalLocation(tz.UTC);
        return tz.UTC;
      }

      final targetOffsetMs = now.timeZoneOffset.inMilliseconds;
      final epochMs = now.millisecondsSinceEpoch;
      tz.Location? etcMatch;
      tz.Location? firstMatch;

      for (final location in tz.timeZoneDatabase.locations.values) {
        if (location.timeZone(epochMs).offset == targetOffsetMs) {
          firstMatch ??= location;
          if (location.name.startsWith('Etc/GMT')) {
            etcMatch = location;
            break;
          }
        }
      }

      final matched = etcMatch ?? firstMatch;
      if (matched != null) {
        tz.setLocalLocation(matched);
        return matched;
      }
    }

    tz.setLocalLocation(tz.UTC);
    return tz.UTC;
  }
}
