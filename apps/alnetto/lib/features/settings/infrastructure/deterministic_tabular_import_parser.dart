import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Fast, 0ms, deterministic offline parser for AlNetto standard CSV/XLSX exports
/// and pre-formatted user templates.
///
/// Automatically enriches missing categories or tags using [SmartCategorizer] or
/// [SemanticTaxonomy].
final class DeterministicTabularImportParser {
  /// Creates a [DeterministicTabularImportParser].
  const DeterministicTabularImportParser({this.categorizer, this.clock = const SystemClock()});

  /// Optional smart categorizer for heuristic enrichment.
  final SmartCategorizer? categorizer;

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

    for (var r = 1; r < rows.length; r++) {
      final row = rows[r];
      if (row.isEmpty || row.every((c) => c.trim().isEmpty)) continue;

      final title = _getCell(row, titleCol).trim();
      if (title.isEmpty) continue;

      final amount = _parseAmount(_getCell(row, amountCol), isCentsCol: isCentsCol);
      if (amount == null) continue;

      final startDate =
          _parseDate(_getOptionalCell(row, colMap, ['start_date', 'data_inizio'])) ??
          DateTime.utc(now.year, now.month, now.day);

      final rawEndDate = _parseDate(_getOptionalCell(row, colMap, ['end_date', 'data_fine']));
      final endDate = rawEndDate != null && !rawEndDate.isBefore(startDate) ? rawEndDate : null;

      final recurrence = _parseRecurrence(row, colMap, startDate);

      final notes = _getOptionalCell(row, colMap, ['notes', 'note']);
      final isPaused = _parseBool(_getOptionalCell(row, colMap, ['is_paused', 'in_pausa']));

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
        final enriched = await _enrichFromTitle(title);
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
          notes: notes,
          source: source,
        ),
      );
    }

    return candidates.isEmpty ? null : candidates;
  }

  Future<({CategoryId primaryCategoryId, String? iconKey, String? colorKey, String? tag})>
  _enrichFromTitle(String title) async {
    if (categorizer != null) {
      final suggestions = await categorizer!.suggest(title: title);
      if (suggestions.isNotEmpty) {
        final top = suggestions.first;
        return (
          primaryCategoryId: top.primaryCategoryId,
          iconKey: top.iconKey,
          colorKey: top.colorKey,
          tag: top.suggestedTag,
        );
      }
    }

    // Direct Taxonomy keyword lookup
    final lower = title.toLowerCase();
    for (final entry in SemanticTaxonomy.all) {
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

    return (
      primaryCategoryId: SystemCategories.subscriptionsId,
      iconKey: 'subscriptions',
      colorKey: 'indigo',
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

  Money? _parseAmount(String raw, {required bool isCentsCol}) {
    if (raw.isEmpty) return null;
    final cleaned = raw.replaceAll(RegExp(r'[^\d.,-]'), '').trim();
    if (cleaned.isEmpty) return null;

    if (isCentsCol) {
      final centsOnly = cleaned.replaceAll(RegExp(r'[^\d-]'), '');
      final cents = int.tryParse(centsOnly);
      if (cents != null && cents > 0 && cents <= Money.maxAllowedMinorUnits) {
        return Money.fromCents(cents);
      }
      return null;
    }

    return _parseDecimalMoney(cleaned);
  }

  static Money? _parseDecimalMoney(String cleaned) {
    if (cleaned.startsWith('-')) return null;
    final signless = cleaned;

    final lastDot = signless.lastIndexOf('.');
    final lastComma = signless.lastIndexOf(',');

    String integerPart;
    String decimalPart;

    if (lastDot != -1 && lastComma != -1) {
      if (lastDot > lastComma) {
        integerPart = signless.substring(0, lastDot).replaceAll(',', '');
        decimalPart = signless.substring(lastDot + 1);
      } else {
        integerPart = signless.substring(0, lastComma).replaceAll('.', '');
        decimalPart = signless.substring(lastComma + 1);
      }
    } else if (lastComma != -1) {
      final afterComma = signless.substring(lastComma + 1);
      if (afterComma.length <= 2) {
        integerPart = signless.substring(0, lastComma);
        decimalPart = afterComma;
      } else {
        integerPart = signless.replaceAll(',', '');
        decimalPart = '';
      }
    } else if (lastDot != -1) {
      final afterDot = signless.substring(lastDot + 1);
      if (afterDot.length <= 2) {
        integerPart = signless.substring(0, lastDot);
        decimalPart = afterDot;
      } else {
        integerPart = signless.replaceAll('.', '');
        decimalPart = '';
      }
    } else {
      integerPart = signless;
      decimalPart = '';
    }

    final intUnits = int.tryParse(integerPart) ?? 0;
    var centsPart = 0;
    if (decimalPart.isNotEmpty) {
      final padded = decimalPart.padRight(2, '0').substring(0, 2);
      centsPart = int.tryParse(padded) ?? 0;
    }

    const maxInt64 = 0x7FFFFFFFFFFFFFFF;
    if (intUnits > (maxInt64 - centsPart) ~/ 100) return null;

    final totalMinorUnits = intUnits * 100 + centsPart;
    if (totalMinorUnits <= 0 || totalMinorUnits > Money.maxAllowedMinorUnits) return null;

    return Money.fromCents(totalMinorUnits);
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

  DateTime? _parseDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      if (raw.contains('/')) {
        final parts = raw.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          return DateTime.utc(year, month, day);
        }
      }
      return DateTime.parse(raw.contains('T') ? raw : '${raw}T00:00:00.000Z');
    } on Object catch (_) {
      return null;
    }
  }

  bool _parseBool(String? raw) {
    if (raw == null) return false;
    final lower = raw.trim().toLowerCase();
    return lower == '1' || lower == 'true' || lower == 'si' || lower == 'sì' || lower == 'yes';
  }
}
