import 'dart:async';

import 'package:alnetto_domain/src/entities/monthly_income.dart';
import 'package:alnetto_domain/src/entities/monthly_income_override.dart';
import 'package:alnetto_domain/src/money/money.dart';
import 'package:alnetto_domain/src/repositories/income_repository.dart';
import 'package:alnetto_domain/src/repositories/user_profile_repository.dart';
import 'package:alnetto_domain/src/time/year_month.dart';

/// In-memory fake implementation of [IncomeRepository] for unit testing and visual previews.
final class FakeIncomeRepository implements IncomeRepository {
  /// Creates a [FakeIncomeRepository] with optional [initialBaseIncome] and [initialOverrides].
  ///
  /// If a [UserProfileRepository] is provided, base income changes will sync with it.
  FakeIncomeRepository({
    Money? initialBaseIncome,
    List<MonthlyIncomeOverride> initialOverrides = const [],
    this._userProfileRepository,
  }) : _baseIncome = initialBaseIncome {
    for (final override in initialOverrides) {
      _overrides[override.yearMonth] = override;
    }
  }

  final UserProfileRepository? _userProfileRepository;
  Money? _baseIncome;
  final Map<YearMonth, MonthlyIncomeOverride> _overrides = {};

  final StreamController<Money?> _baseIncomeController = StreamController<Money?>.broadcast();
  final StreamController<List<MonthlyIncomeOverride>> _overridesController =
      StreamController<List<MonthlyIncomeOverride>>.broadcast();

  @override
  Stream<Money?> watchBaseIncome() async* {
    yield _baseIncome;
    yield* _baseIncomeController.stream;
  }

  @override
  Future<Money?> getBaseIncome() async {
    if (_userProfileRepository != null) {
      final profile = await _userProfileRepository.getProfile();
      return profile?.baseMonthlyIncome ?? _baseIncome;
    }
    return _baseIncome;
  }

  @override
  Future<void> setBaseIncome(Money? income) async {
    _baseIncome = income;
    if (_userProfileRepository != null) {
      final profile = await _userProfileRepository.getProfile();
      if (profile != null) {
        await _userProfileRepository.saveProfile(
          profile.copyWith(baseMonthlyIncome: income, clearBaseMonthlyIncome: income == null),
        );
      }
    }
    _baseIncomeController.add(_baseIncome);
  }

  @override
  Stream<MonthlyIncomeOverride?> watchOverride(YearMonth yearMonth) async* {
    yield _overrides[yearMonth];
    yield* _overridesController.stream.map(
      (list) => list.where((o) => o.yearMonth == yearMonth).firstOrNull,
    );
  }

  @override
  Future<MonthlyIncomeOverride?> getOverride(YearMonth yearMonth) async {
    return _overrides[yearMonth];
  }

  @override
  Stream<List<MonthlyIncomeOverride>> watchOverrides() async* {
    yield _sortedOverrides();
    yield* _overridesController.stream;
  }

  @override
  Future<List<MonthlyIncomeOverride>> getOverrides() async {
    return _sortedOverrides();
  }

  @override
  Future<void> setOverride(MonthlyIncomeOverride override) async {
    _overrides[override.yearMonth] = override;
    _overridesController.add(_sortedOverrides());
  }

  @override
  Future<void> deleteOverride(YearMonth yearMonth) async {
    _overrides.remove(yearMonth);
    _overridesController.add(_sortedOverrides());
  }

  @override
  Stream<MonthlyIncome> watchMonthlyIncome(YearMonth yearMonth) {
    late final StreamController<MonthlyIncome> controller;
    StreamSubscription<Money?>? baseSub;
    StreamSubscription<List<MonthlyIncomeOverride>>? overridesSub;

    void pushCurrent() {
      if (!controller.isClosed) {
        final base = _baseIncome;
        final override = _overrides[yearMonth];
        controller.add(
          MonthlyIncome(yearMonth: yearMonth, baseIncome: base, incomeOverride: override),
        );
      }
    }

    controller = StreamController<MonthlyIncome>.broadcast(
      onListen: () {
        pushCurrent();
        baseSub = _baseIncomeController.stream.listen((_) => pushCurrent());
        overridesSub = _overridesController.stream.listen((_) => pushCurrent());
      },
      onCancel: () {
        unawaited(baseSub?.cancel());
        unawaited(overridesSub?.cancel());
      },
    );

    return controller.stream;
  }

  @override
  Future<MonthlyIncome> getMonthlyIncome(YearMonth yearMonth) async {
    final base = await getBaseIncome();
    final override = await getOverride(yearMonth);
    return MonthlyIncome(yearMonth: yearMonth, baseIncome: base, incomeOverride: override);
  }

  List<MonthlyIncomeOverride> _sortedOverrides() {
    return List<MonthlyIncomeOverride>.unmodifiable(
      _overrides.values.toList()..sort((a, b) => a.yearMonth.compareTo(b.yearMonth)),
    );
  }

  /// Closes underlying streams.
  Future<void> close() async {
    await _baseIncomeController.close();
    await _overridesController.close();
  }
}
