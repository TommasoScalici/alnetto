import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/foundation.dart';

/// Origin source of an imported recurring expense candidate.
enum ImportCandidateSource {
  /// Parsed deterministically from an AlNetto full export.
  deterministicStandard,

  /// Parsed deterministically from an AlNetto template with local categorization enrichment.
  deterministicTemplate,

  /// Converted on-the-fly using Google Gemini Cloud AI for PRO users.
  aiGeminiPro,
}

/// An immutable candidate recurring expense extracted from a backup, CSV, or Excel file,
/// pending human-in-the-loop review and confirmation before database persistence.
@immutable
final class ImportedExpenseCandidate {
  /// Creates an [ImportedExpenseCandidate].
  const ImportedExpenseCandidate({
    required this.id,
    required this.title,
    required this.amount,
    required this.recurrence,
    required this.primaryCategoryId,
    required this.startDate,
    this.secondaryTagNames = const [],
    this.suggestedIconKey,
    this.suggestedColorKey,
    this.endDate,
    this.isPaused = false,
    this.notes,
    this.isSelected = true,
    this.source = ImportCandidateSource.deterministicStandard,
  });

  /// Unique temporary client-side identifier for UI list keying.
  final String id;

  /// Expense title.
  final String title;

  /// Monetary amount in integer cents.
  final Money amount;

  /// Recurrence cadence model.
  final Recurrence recurrence;

  /// Primary system pillar category identifier.
  final CategoryId primaryCategoryId;

  /// Optional names of secondary tags.
  final List<String> secondaryTagNames;

  /// Visual icon key for UI presentation.
  final String? suggestedIconKey;

  /// Color token key for UI presentation.
  final String? suggestedColorKey;

  /// Effective start date.
  final DateTime startDate;

  /// Optional end date.
  final DateTime? endDate;

  /// Whether the recurring expense is initially paused.
  final bool isPaused;

  /// Optional user notes.
  final String? notes;

  /// Whether this candidate is selected for inclusion by the user.
  final bool isSelected;

  /// The ingestion source mechanism.
  final ImportCandidateSource source;

  /// Returns a copy of this candidate with updated fields.
  ImportedExpenseCandidate copyWith({
    String? id,
    String? title,
    Money? amount,
    Recurrence? recurrence,
    CategoryId? primaryCategoryId,
    List<String>? secondaryTagNames,
    String? suggestedIconKey,
    String? suggestedColorKey,
    DateTime? startDate,
    DateTime? endDate,
    bool? isPaused,
    String? notes,
    bool? isSelected,
    ImportCandidateSource? source,
  }) {
    return ImportedExpenseCandidate(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      recurrence: recurrence ?? this.recurrence,
      primaryCategoryId: primaryCategoryId ?? this.primaryCategoryId,
      secondaryTagNames: secondaryTagNames ?? this.secondaryTagNames,
      suggestedIconKey: suggestedIconKey ?? this.suggestedIconKey,
      suggestedColorKey: suggestedColorKey ?? this.suggestedColorKey,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isPaused: isPaused ?? this.isPaused,
      notes: notes ?? this.notes,
      isSelected: isSelected ?? this.isSelected,
      source: source ?? this.source,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImportedExpenseCandidate &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          amount == other.amount &&
          recurrence == other.recurrence &&
          primaryCategoryId == other.primaryCategoryId &&
          listEquals(secondaryTagNames, other.secondaryTagNames) &&
          suggestedIconKey == other.suggestedIconKey &&
          suggestedColorKey == other.suggestedColorKey &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          isPaused == other.isPaused &&
          notes == other.notes &&
          isSelected == other.isSelected &&
          source == other.source;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    amount,
    recurrence,
    primaryCategoryId,
    Object.hashAll(secondaryTagNames),
    suggestedIconKey,
    suggestedColorKey,
    startDate,
    endDate,
    isPaused,
    notes,
    isSelected,
    source,
  );
}
