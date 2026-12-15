import 'dart:async';
import 'dart:convert';

import 'package:alnetto/app/bootstrap.dart';
import 'package:alnetto/app/providers.dart';
import 'package:alnetto/app/router/deep_link_uri.dart';
import 'package:alnetto/features/settings/application/data_backup_service.dart';
import 'package:alnetto/features/settings/application/data_export_import_service.dart';
import 'package:alnetto/features/settings/application/reminder_sync_coordinator.dart';
import 'package:alnetto/features/settings/domain/import_parse_result.dart';
import 'package:alnetto/features/settings/domain/imported_expense_candidate.dart';
import 'package:alnetto/features/settings/infrastructure/file_transfer_service.dart';
import 'package:alnetto/features/settings/infrastructure/gemini_tabular_import_converter.dart';
import 'package:alnetto/features/settings/infrastructure/notification_service.dart';
import 'package:alnetto/features/settings/presentation/widgets/data_import_bottom_sheet.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/pump_alnetto.dart';

class _SpyNotificationsPlugin extends Fake implements FlutterLocalNotificationsPlugin {
  final List<(int id, tz.TZDateTime date)> scheduled = [];
  bool canceledAll = false;

  @override
  Future<bool?> initialize(
    InitializationSettings initializationSettings, {
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback? onDidReceiveBackgroundNotificationResponse,
  }) async => true;

  @override
  Future<NotificationAppLaunchDetails?> getNotificationAppLaunchDetails() async => null;

  @override
  Future<void> cancelAll() async {
    canceledAll = true;
    scheduled.clear();
  }

  @override
  Future<void> zonedSchedule(
    int id,
    String? title,
    String? body,
    tz.TZDateTime scheduledDate,
    NotificationDetails notificationDetails, {
    required AndroidScheduleMode androidScheduleMode,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    scheduled.add((id, scheduledDate));
  }
}

class _OversizedLauncher extends StatelessWidget {
  const _OversizedLauncher();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => unawaited(DataImportBottomSheet.show(context)),
          child: const Text('Open'),
        ),
      ),
    );
  }
}

void main() {
  group('Batch 31 Import, DeepLink & Reminder Hardening', () {
    late AlNettoDataStore store;
    late FakeClock clock;
    final now = DateTime.utc(2026, 11, 10, 9);

    setUp(() async {
      clock = FakeClock(now);
      store = AlNettoDataStore.inMemory(clock: clock);
      await ensureDefaultCategoriesSeeded(store.categories);
    });

    tearDown(() async {
      await store.close();
    });

    test(
      'H3: commitImportedCandidates deduplicates secondary tags and clamps Firestore limits',
      () async {
        final service = DataExportImportService(
          store: store,
          clock: clock,
          fileTransfer: FakeFileTransferService(),
          backupService: DataBackupService(store: store, clock: clock),
        );

        final saved = await service.commitImportedCandidates([
          ImportedExpenseCandidate(
            id: 'cand-1',
            title: 'A' * 250,
            amount: const Money.fromCents(1999),
            recurrence: Monthly(1),
            primaryCategoryId: SystemCategories.subscriptionsId,
            secondaryTagNames: ['Streaming', 'streaming', 'B' * 130],
            startDate: now,
            notes: 'N' * 2300,
          ),
        ]);

        expect(saved, equals(1));
        final expenses = await store.expenses.getExpenses();
        expect(expenses, hasLength(1));
        expect(expenses.single.title.length, equals(200));
        expect(expenses.single.notes?.length, equals(2000));
        expect(expenses.single.categoryIds, hasLength(3));

        final categories = await store.categories.getCategories();
        expect(categories.every((c) => c.name.length <= 100), isTrue);
      },
    );

    test(
      'M9: GeminiTabularImportConverter handles stringified numbers and clamps intervals',
      () async {
        final converter = GeminiTabularImportConverter(
          clock: clock,
          textGenerator: (_) async => jsonEncode([
            <String, Object?>{
              'title': 'Manutenzione Caldaia',
              'amountMinorUnits': 9000,
              'recurrenceKind': 'everyNMonths',
              'intervalMonths': '360',
              'dayOfMonth': '15',
              'primaryCategoryId': 'cat-utilities',
            },
          ]),
        );

        final result = await converter.convert(
          rows: const [
            ['Servizio', 'Importo'],
            ['Caldaia', '90'],
          ],
          isProUser: true,
          fileName: 'caldaia.csv',
        );

        expect(result, isA<ImportParseSuccess>());
        final candidate = (result as ImportParseSuccess).candidates.single;
        expect(
          candidate.recurrence,
          const EveryNMonths.fromTrusted(intervalMonths: 120, dayOfMonth: 15),
        );
      },
    );

    test('M5: DeepLinkUri falls back safely on malformed percent-encoded host', () {
      expect(
        DeepLinkUri.normalizeAppPath(Uri.parse('alnetto://%FF/expenses')),
        equals('/dashboard'),
      );
      expect(
        DeepLinkUri.normalizeAppPath(Uri.parse('alnetto://%C3%28/expenses')),
        equals('/dashboard'),
      );
    });

    test('M8: BackupJsonCodec defaults missing notificationsEnabled to false', () async {
      final backupService = DataBackupService(store: store, clock: clock);
      final json = jsonEncode(<String, Object?>{
        'version': 2,
        'appVersion': '1.11.0',
        'userProfile': <String, Object?>{'id': 'usr-1', 'isGuest': true},
        'categories': const <Map<String, Object?>>[],
        'expenses': const <Map<String, Object?>>[],
      });

      await backupService.importBackupJson(json);
      final profile = await store.userProfiles.getProfile();
      expect(profile?.notificationsEnabled, isFalse);
    });

    test(
      'M8: ReminderSyncCoordinator skips scheduling when OS notification permission is denied',
      () async {
        final fakeNotifications = FakeNotificationService()..permissionGranted = false;
        final container = ProviderContainer(
          overrides: [
            dataStoreProvider.overrideWithValue(store),
            notificationServiceProvider.overrideWithValue(fakeNotifications),
          ],
        );
        addTearDown(container.dispose);

        final coordinator = container.read(reminderSyncCoordinatorProvider.notifier);
        final profile = UserProfile.guest(
          id: const UserProfileId('usr-m8'),
          now: now,
        ).copyWith(notificationsEnabled: true);

        await coordinator.syncReminders(
          profile: profile,
          expenses: [
            Expense(
              id: const ExpenseId.fromTrusted('exp-m8'),
              title: 'Fibra',
              amount: const Money.fromCents(2990),
              recurrence: Monthly(20),
              categoryIds: const [SystemCategories.utilitiesId],
              startDate: now,
            ),
          ],
        );

        expect(fakeNotifications.scheduledReminders, isEmpty);
        expect(fakeNotifications.cancelCount, greaterThanOrEqualTo(1));
      },
    );

    testWidgets('M4a: DataImportBottomSheet shows error snackbar when picked file exceeds 10 MB', (
      tester,
    ) async {
      final fileTransfer = FakeFileTransferService()
        ..queuedPickFiles.add(
          PickedTransferFile(
            name: 'huge.csv',
            bytes: List<int>.filled(FileTransferService.defaultMaxPickBytes + 1, 65),
          ),
        );

      await tester.pumpAlNetto(
        store: store,
        clock: clock,
        overrides: [fileTransferServiceProvider.overrideWithValue(fileTransfer)],
        child: const _OversizedLauncher(),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seleziona file (.xlsx, .csv, .json)'));
      await tester.pumpAndSettle();

      expect(find.text('Il file supera la dimensione massima consentita (10 MB).'), findsOneWidget);
    });

    test('M9: FlutterLocalNotificationService caps scheduled alarms at maxScheduledAlarms earliest-first', () async {
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.UTC);
      final spyPlugin = _SpyNotificationsPlugin();
      final service = FlutterLocalNotificationService(plugin: spyPlugin, clock: clock);

      final reminders = List.generate(450, (index) {
        final reverseOrderHours = 450 - index;
        return ScheduledExpenseReminder(
          notificationId: index + 1,
          expenseId: ExpenseId.fromTrusted('exp-$index'),
          expenseTitle: 'Expense $index',
          amount: const Money.fromCents(1000),
          dueDate: now.add(Duration(hours: reverseOrderHours + 24)),
          scheduledAt: now.add(Duration(hours: reverseOrderHours)),
          daysBefore: 1,
        );
      });

      await service.scheduleReminders(
        reminders: reminders,
        titleBuilder: (r) => r.expenseTitle,
        bodyBuilder: (r) => 'Body',
      );

      expect(spyPlugin.canceledAll, isTrue);
      expect(spyPlugin.scheduled, hasLength(FlutterLocalNotificationService.maxScheduledAlarms));
      expect(
        spyPlugin.scheduled.first.$2,
        equals(tz.TZDateTime.from(now.add(const Duration(hours: 1)), tz.UTC)),
      );
      expect(
        spyPlugin.scheduled.last.$2,
        equals(tz.TZDateTime.from(now.add(const Duration(hours: 400)), tz.UTC)),
      );
    });
  });
}
