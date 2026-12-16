import 'dart:async';

import 'package:alnetto/features/home_widget/data/home_widget_service.dart';
import 'package:alnetto/features/home_widget/domain/home_widget_snapshot.dart';

/// In-memory fake implementation of [HomeWidgetService] for headless tests and previews.
final class FakeHomeWidgetService implements HomeWidgetService {
  /// Creates a [FakeHomeWidgetService].
  FakeHomeWidgetService({this.initialUri});

  /// The URI that was initially launched with the app, if any.
  final Uri? initialUri;
  final StreamController<Uri?> _clickController = StreamController<Uri?>.broadcast();

  HomeWidgetSnapshot? _latestSnapshot;
  int _updateCount = 0;
  int _clearCount = 0;
  int _initialLaunchCheckCount = 0;

  /// The most recent snapshot passed to [updateSnapshot].
  HomeWidgetSnapshot? get latestSnapshot => _latestSnapshot;

  /// Number of times [updateSnapshot] has been called.
  int get updateCount => _updateCount;

  /// Number of times [clearSnapshot] has been called.
  int get clearCount => _clearCount;

  /// Number of times [getInitiallyLaunchedUri] has been invoked.
  int get initialLaunchCheckCount => _initialLaunchCheckCount;

  @override
  Future<void> updateSnapshot(HomeWidgetSnapshot snapshot) async {
    _latestSnapshot = snapshot;
    _updateCount++;
  }

  @override
  Future<void> clearSnapshot() async {
    _latestSnapshot = null;
    _clearCount++;
  }

  @override
  Future<Uri?> getInitiallyLaunchedUri() async {
    _initialLaunchCheckCount++;
    return initialUri;
  }

  @override
  Stream<Uri?> get widgetClickedStream => _clickController.stream;

  /// Simulates a user tapping on an interactive element of the widget.
  void simulateWidgetClick(Uri uri) {
    _clickController.add(uri);
  }

  /// Closes internal stream controllers.
  void dispose() {
    unawaited(_clickController.close());
  }
}
