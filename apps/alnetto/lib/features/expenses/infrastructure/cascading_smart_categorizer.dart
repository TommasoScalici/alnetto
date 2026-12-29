import 'dart:async';

import 'package:alnetto_domain/alnetto_domain.dart';

/// Hybrid cascading implementation of [SmartCategorizer] coordinating:
/// - **Tier 1 (User Historical Memory)** & **Tier 2 (Deterministic Semantic Taxonomy)** via [localCategorizer]
/// - **Tier 3 (Cloud AI / Gemini Flash)** via [cloudCategorizer]
///
/// Ensures zero-latency offline performance when local confidence is high,
/// seamlessly escalating to Cloud AI only after [cloudDebounceDuration] when
/// typing settles on ambiguous, long-tail, or unknown expenses.
final class CascadingSmartCategorizer implements SmartCategorizer {
  /// Creates a [CascadingSmartCategorizer].
  CascadingSmartCategorizer({
    required this.localCategorizer,
    required this.cloudCategorizer,
    this.localHighConfidenceThreshold = 0.85,
    this.cloudDebounceDuration = defaultCloudDebounceDuration,
  });

  /// Default debounce delay applied before escalating to [cloudCategorizer].
  static const Duration defaultCloudDebounceDuration = Duration(milliseconds: 400);

  /// The local engine executing Tier 1 (history) and Tier 2 (taxonomy).
  final SmartCategorizer localCategorizer;

  /// The cloud AI engine executing Tier 3 (Gemini Flash).
  final SmartCategorizer cloudCategorizer;

  /// Confidence threshold above which local results are returned immediately
  /// without invoking the cloud API.
  final double localHighConfidenceThreshold;

  /// Debounce window before invoking [cloudCategorizer].
  final Duration cloudDebounceDuration;

  int _cloudRequestSequence = 0;
  Timer? _pendingCloudTimer;
  Completer<bool>? _pendingCloudCompleter;

  /// Cancels any pending debounced cloud escalation timer.
  void dispose() {
    _cloudRequestSequence++;
    _cancelPendingCloudDebounce();
  }

  void _cancelPendingCloudDebounce() {
    _pendingCloudTimer?.cancel();
    _pendingCloudTimer = null;
    final pending = _pendingCloudCompleter;
    _pendingCloudCompleter = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete(false);
    }
  }

  Future<bool> _waitForCloudDebounce(int sequence) {
    if (cloudDebounceDuration <= Duration.zero) {
      return Future<bool>.syncValue(sequence == _cloudRequestSequence);
    }
    final completer = Completer<bool>();
    _pendingCloudCompleter = completer;
    _pendingCloudTimer = Timer(cloudDebounceDuration, () {
      _pendingCloudTimer = null;
      if (identical(_pendingCloudCompleter, completer)) {
        _pendingCloudCompleter = null;
      }
      if (!completer.isCompleted) {
        completer.complete(sequence == _cloudRequestSequence);
      }
    });
    return completer.future;
  }

  @override
  Future<List<CategorySuggestion>> suggest({
    required String title,
    String? languageCode,
    int limit = 3,
  }) async {
    final requestSeq = ++_cloudRequestSequence;
    _cancelPendingCloudDebounce();

    final trimmed = title.trim();
    if (trimmed.length < 2) return const [];

    // 1. Query local engine (0ms, 100% offline)
    final localSuggestions = await localCategorizer.suggest(
      title: trimmed,
      languageCode: languageCode,
      limit: limit,
    );

    // 2. If local engine produced a high-confidence match, return immediately.
    final hasHighConfidenceMatch = localSuggestions.any(
      (s) => s.confidence >= localHighConfidenceThreshold,
    );

    if (hasHighConfidenceMatch) {
      return localSuggestions;
    }

    // 3. Debounce escalation to Tier 3 Cloud AI (Gemini Flash)
    final shouldEscalate = await _waitForCloudDebounce(requestSeq);
    if (!shouldEscalate || requestSeq != _cloudRequestSequence) {
      return localSuggestions;
    }

    var cloudSuggestions = const <CategorySuggestion>[];
    try {
      cloudSuggestions = await cloudCategorizer.suggest(
        title: trimmed,
        languageCode: languageCode,
        limit: limit,
      );
    } on Exception catch (_) {
      // Cloud AI errors must silently fall back to local suggestions.
    }

    // 4. If Cloud AI returned predictions, merge with local suggestions
    if (cloudSuggestions.isNotEmpty) {
      final deduped = <String, CategorySuggestion>{};

      // Add cloud suggestions first (higher priority for obscure queries)
      for (final s in cloudSuggestions) {
        final key = '${s.primaryCategoryId.value}__${s.suggestedTag.toLowerCase()}';
        deduped[key] = s;
      }

      // Add local suggestions if not already present or if higher confidence
      for (final s in localSuggestions) {
        final key = '${s.primaryCategoryId.value}__${s.suggestedTag.toLowerCase()}';
        if (!deduped.containsKey(key) || s.confidence > deduped[key]!.confidence) {
          deduped[key] = s;
        }
      }

      final merged = deduped.values.toList()..sort((a, b) => b.confidence.compareTo(a.confidence));

      return merged.take(limit).toList(growable: false);
    }

    // 5. Silent fallback to whatever local engine found
    return localSuggestions;
  }
}
