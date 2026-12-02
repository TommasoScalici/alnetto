import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/infrastructure/tabular_value_parser.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Fast, 0ms, deterministic offline parser for AlNetto standard CSV/XLSX exports
/// and pre-formatted user templates.
///
/// Automatically enriches missing categories or tags using [SmartCategorizer] or
/// [SemanticTaxonomy].
final class DeterministicTabularImportParser {
  /// Creates a [DeterministicTabularImportParser].
  const DeterministicTabularImportParser({
    this.categorizer,
    this.categoryRepository,
    this.clock = const SystemClock(),
  });

  /// Optional smart categorizer for heuristic enrichment.
  final SmartCategorizer? categorizer;

  /// Optional category repository used to exclude hidden pillars from enrichment.
  final CategoryRepository? categoryRepository;

  /// Clock source for default timestamps.
  final Clock clock;

  /// Attempts to parse [rows] deterministically.
  ///
  /// Returns `null` if the header row does not match known AlNetto standard or
  /// template schemas (indicating the file should fall back to Gemini AI for PRO users).
  Future<List<ImportedExpenseCandidate>?> parse(List<List<String>> rows) async {
    if (rows.length < 2) return null;

    final headerRow = rows.first;
    final colMap = _buildColumnMap(headerRow);

    // Required columns check: must have title and amount
    final titleCol = colMap['title'] ?? colMap['titolo'];
    int? amountCol;
    var isCentsCol = false;

    if (colMap.containsKey('amount_cents')) {
      amountCol = colMap['amount_cents'];
      isCentsCol = true;
    } else if (colMap.containsKey('importo_centesimi')) {
      amountCol = colMap['importo_centesimi'];
      isCentsCol = true;
    } else if (colMap.containsKey('amount_minor_units')) {
      amountCol = colMap['amount_minor_units'];
      isCentsCol = true;
    } else if (colMap.containsKey('amount')) {
      amountCol = colMap['amount'];
    } else if (colMap.containsKey('importo')) {
      amountCol = colMap['importo'];
    }

    if (titleCol == null || amountCol == null) {
      return null;
    }

    final isStandardExport =
        colMap.containsKey('primary_category_id') || colMap.containsKey('recurrence_kind');

    final source = isStandardExport
        ? ImportCandidateSource.deterministicStandard
        : ImportCandidateSource.deterministicTemplate;

    final candidates = <ImportedExpenseCandidate>[];
    final now = clock.now();
    final visiblePrimaryIds = await _resolveVisiblePrimaryIds();

    for (var r = 1; r < rows.length; r++) {
      final row = rows[r];
      if (row.isEmpty || row.every((c) => c.trim().isEmpty)) continue;

      final title = _getCell(row, titleCol).trim();
      if (title.isEmpty) continue;

      final currency =
          Currency.tryFromCode(_getOptionalCell(row, colMap, ['currency', 'valuta']) ?? '') ??
          Currency.eur;
      final amount = TabularValueParser.parseAmount(
        _getCell(row, amountCol),
        isCentsCol: isCentsCol,
        currency: currency,
      );
      if (amount == null) continue;

      final startDate =
          TabularValueParser.parseDate(
            _getOptionalCell(row, colMap, ['start_date', 'data_inizio']),
          ) ??
          DateTime.utc(now.year, now.month, now.day);

      final rawEndDate = TabularValueParser.parseDate(
        _getOptionalCell(row, colMap, ['end_date', 'data_fine']),
      );
      final endDate = rawEndDate != null && !rawEndDate.isBefore(startDate) ? rawEndDate : null;

      final recurrence = _parseRecurrence(row, colMap, startDate);

      final notes = _getOptionalCell(row, colMap, ['notes', 'note']);
      final isPaused = TabularValueParser.parseBool(
        _getOptionalCell(row, colMap, ['is_paused', 'in_pausa']),
      );
      final isVariableAmount = TabularValueParser.parseBool(
        _getOptionalCell(row, colMap, ['is_variable_amount', 'importo_variabile']),
      );
      Money? lastBilledAmount;
      DateTime? lastBilledDate;
      if (isVariableAmount) {
        final rawBillCents = _getOptionalCell(row, colMap, [
          'last_billed_amount_cents',
          'ultima_bolletta_centesimi',
        ]);
        if (rawBillCents != null) {
          lastBilledAmount = TabularValueParser.parseAmount(
            rawBillCents,
            isCentsCol: true,
            currency: currency,
            allowZero: true,
          );
        } else {
          final rawBillDecimal = _getOptionalCell(row, colMap, [
            'last_billed_amount',
            'ultima_bolletta',
          ]);
          if (rawBillDecimal != null) {
            lastBilledAmount = TabularValueParser.parseAmount(
              rawBillDecimal,
              isCentsCol: false,
              currency: currency,
              allowZero: true,
            );
          }
        }
        lastBilledDate = TabularValueParser.parseDate(
          _getOptionalCell(row, colMap, ['last_billed_date', 'data_ultima_bolletta']),
        );
      }
      final rawReminder = _getOptionalCell(row, colMap, ['reminder_enabled', 'promemoria_attivo']);
      final reminderEnabled = rawReminder == null || TabularValueParser.parseBool(rawReminder);

      // Category & Tag Resolution
      final rawCatId = _getOptionalCell(row, colMap, [
        'primary_category_id',
        'categoria_primaria',
        'pilastro',
      ]);

      final rawTags = _getOptionalCell(row, colMap, ['secondary_tags', 'tag_secondari', 'tag']);
      final parsedTags = rawTags != null && rawTags.isNotEmpty
          ? rawTags.split(RegExp('[,;|]')).map((t) => t.trim()).where((t) => t.isNotEmpty).toList()
          : <String>[];

      CategoryId primaryCatId;
      String? iconKey;
      String? colorKey;

      if (rawCatId != null && SystemCategories.isSystemId(rawCatId)) {
        primaryCatId = CategoryId.fromTrusted(rawCatId);
      } else {
        // Enrich via categorizer or taxonomy
        final enriched = await _enrichFromTitle(title, visiblePrimaryIds: visiblePrimaryIds);
        primaryCatId = enriched.primaryCategoryId;
        iconKey = enriched.iconKey;
        colorKey = enriched.colorKey;
        if (parsedTags.isEmpty && enriched.tag != null) {
          parsedTags.add(enriched.tag!);
        }
      }

      candidates.add(
        ImportedExpenseCandidate(
          id: 'candidate_${r}_${clock.now().microsecondsSinceEpoch}',
          title: title,
          amount: amount,
          recurrence: recurrence,
          primaryCategoryId: primaryCatId,
          secondaryTagNames: parsedTags,
          suggestedIconKey: iconKey,
          suggestedColorKey: colorKey,
          startDate: startDate,
          endDate: endDate,
          isPaused: isPaused,
          reminderEnabled: reminderEnabled,
          isVariableAmount: isVariableAmount,
          lastBilledAmount: lastBilledAmount,
          lastBilledDate: lastBilledDate,
          notes: notes,
          source: source,
        ),
      );
    }

    return candidates.isEmpty ? null : candidates;
  }

  Future<Set<CategoryId>?> _resolveVisiblePrimaryIds() async {
    if (categoryRepository == null) return null;
    try {
      final visibleCats = await categoryRepository!.getCategories(includeHidden: false);
      final visibleSystem = {
        for (final c in visibleCats)
          if (c.isSystem) c.id,
      };
      return visibleSystem.isNotEmpty ? visibleSystem : null;
    } on Object {
      return null;
    }
  }

  Future<({CategoryId primaryCategoryId, String? iconKey, String? colorKey, String? tag})>
  _enrichFromTitle(String title, {Set<CategoryId>? visiblePrimaryIds}) async {
    bool isVisible(CategoryId id) => visiblePrimaryIds == null || visiblePrimaryIds.contains(id);

    if (categorizer != null) {
      final suggestions = await categorizer!.suggest(title: title);
      for (final top in suggestions) {
        if (isVisible(top.primaryCategoryId)) {
          return (
            primaryCategoryId: top.primaryCategoryId,
            iconKey: top.iconKey,
            colorKey: top.colorKey,
            tag: top.suggestedTag,
          );
        }
      }
    }

    // Direct Taxonomy keyword lookup
    final lower = title.toLowerCase();
    for (final entry in SemanticTaxonomy.all) {
      if (!isVisible(entry.primaryCategoryId)) continue;
      for (final kw in entry.keywords) {
        if (lower.contains(kw)) {
          return (
            primaryCategoryId: entry.primaryCategoryId,
            iconKey: entry.iconKey,
            colorKey: entry.colorKey,
            tag: entry.tag,
          );
        }
      }
    }

    final fallbackId = isVisible(SystemCategories.subscriptionsId)
        ? SystemCategories.subscriptionsId
        : visiblePrimaryIds!.first;
    final fallbackCategory = SystemCategories.getById(fallbackId);
    return (
      primaryCategoryId: fallbackId,
      iconKey: fallbackCategory?.iconKey ?? 'subscriptions',
      colorKey: fallbackCategory?.colorKey ?? 'indigo',
      tag: null,
    );
  }

  Map<String, int> _buildColumnMap(List<String> headerRow) {
    final map = <String, int>{};
    for (var i = 0; i < headerRow.length; i++) {
      final key = headerRow[i].trim().toLowerCase().replaceAll(' ', '_');
      map[key] = i;
    }
    return map;
  }

  String _getCell(List<String> row, int index) {
    if (index >= 0 && index < row.length) {
      return row[index];
    }
    return '';
  }

  String? _getOptionalCell(List<String> row, Map<String, int> colMap, List<String> aliases) {
    for (final alias in aliases) {
      final idx = colMap[alias];
      if (idx != null) {
        final val = _getCell(row, idx).trim();
        if (val.isNotEmpty) return val;
      }
    }
    return null;
  }

  Recurrence _parseRecurrence(List<String> row, Map<String, int> colMap, DateTime startDate) {
    final kindRaw = _getOptionalCell(row, colMap, [
      'recurrence_kind',
      'frequenza',
      'cadenza',
    ])?.toLowerCase();

    final dayOfMonth = int.tryParse(
      _getOptionalCell(row, colMap, ['day_of_month', 'giorno_del_mese', 'giorno']) ?? '',
    );
    final weekday = int.tryParse(
      _getOptionalCell(row, colMap, ['weekday', 'giorno_settimana']) ?? '',
    );
    final intervalMonths = int.tryParse(
      _getOptionalCell(row, colMap, ['interval_months', 'intervallo_mesi']) ?? '',
    );
    final monthOfYear = int.tryParse(
      _getOptionalCell(row, colMap, ['month_of_year', 'mese_anno', 'mese']) ?? '',
    );

    if (kindRaw == 'weekly' || kindRaw == 'settimanale') {
      return Weekly(
        (weekday != null && weekday >= 1 && weekday <= 7) ? weekday : startDate.weekday,
      );
    }

    if (kindRaw == 'everynmonths' ||
        kindRaw == 'bimestrale' ||
        kindRaw == 'trimestrale' ||
        kindRaw == 'semestrale') {
      final clampedInterval = intervalMonths != null
          ? (intervalMonths >= 2 ? intervalMonths : 2)
          : null;
      final interval =
          clampedInterval ?? (kindRaw == 'trimestrale' ? 3 : (kindRaw == 'semestrale' ? 6 : 2));
      return EveryNMonths(
        intervalMonths: interval,
        dayOfMonth: (dayOfMonth != null && dayOfMonth >= 1 && dayOfMonth <= 31)
            ? dayOfMonth
            : startDate.day,
      );
    }

    if (kindRaw == 'yearly' || kindRaw == 'annuale') {
      return Yearly(
        month: (monthOfYear != null && monthOfYear >= 1 && monthOfYear <= 12)
            ? monthOfYear
            : startDate.month,
        dayOfMonth: (dayOfMonth != null && dayOfMonth >= 1 && dayOfMonth <= 31)
            ? dayOfMonth
            : startDate.day,
      );
    }

    final dom = (dayOfMonth != null && dayOfMonth >= 1 && dayOfMonth <= 31)
        ? dayOfMonth
        : startDate.day;
    return Monthly(dom);
  }
}
