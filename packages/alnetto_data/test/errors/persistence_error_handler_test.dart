import 'dart:async';

import 'package:alnetto_data/src/errors/persistence_error_handler.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

void main() {
  group('mapDatabaseError & persistence_error_handler', () {
    const testOp = 'testOperation';

    test('rethrows existing AppFailureException directly without alteration', () {
      const existing = AppFailureException(EmptyFieldFailure(fieldName: 'title'));
      final mapped = mapDatabaseError(existing, operation: testOp);

      expect(identical(mapped, existing), isTrue);
    });

    test('uses customHandler if provided and returns non-null failure', () {
      final customEx = Exception('custom');
      final mapped = mapDatabaseError(
        customEx,
        operation: testOp,
        customHandler: (err) => const CategoryInUseFailure(categoryId: 'cat-custom'),
      );

      expect(mapped.failure, equals(const CategoryInUseFailure(categoryId: 'cat-custom')));
    });

    group('SqliteException and DriftWrappedException mapping', () {
      test('maps foreign key violation with onForeignKeyViolation callback', () {
        final sqliteEx = SqliteException(
          extendedResultCode: SqliteExtendedCodes.constraintForeignKey,
          message: 'FOREIGN KEY constraint failed',
        );
        final wrapped = DriftWrappedException(message: 'drift error', cause: sqliteEx);

        final mapped = mapDatabaseError(
          wrapped,
          operation: testOp,
          onForeignKeyViolation: () => const CategoryInUseFailure(categoryId: 'cat-123'),
        );

        expect(mapped.failure, equals(const CategoryInUseFailure(categoryId: 'cat-123')));
      });

      test('maps foreign key violation without callback to StorageFailure', () {
        final sqliteEx = SqliteException(
          extendedResultCode: SqliteExtendedCodes.constraintForeignKey,
          message: 'FOREIGN KEY constraint failed',
        );

        final mapped = mapDatabaseError(sqliteEx, operation: testOp);

        expect(mapped.failure, isA<StorageFailure>());
        final failure = mapped.failure as StorageFailure;
        expect(failure.operation, testOp);
        expect(failure.reason, 'Database foreign key constraint violation.');
        expect(failure.cause, sqliteEx);
      });

      test('maps foreign key violation detected via message text', () {
        final sqliteEx = SqliteException(
          extendedResultCode: 19,
          message: 'FOREIGN KEY constraint failed',
        );

        final mapped = mapDatabaseError(
          sqliteEx,
          operation: testOp,
          onForeignKeyViolation: () =>
              const EntityNotFoundFailure(entityType: 'Category', id: 'cat-404'),
        );

        expect(
          mapped.failure,
          equals(const EntityNotFoundFailure(entityType: 'Category', id: 'cat-404')),
        );
      });

      test('maps CHECK constraint violation by code and by message', () {
        final byCode = SqliteException(
          extendedResultCode: SqliteExtendedCodes.constraintCheck,
          message: 'error',
        );
        final mappedByCode = mapDatabaseError(byCode, operation: testOp);
        expect(mappedByCode.failure, isA<StorageFailure>());
        expect(
          (mappedByCode.failure as StorageFailure).reason,
          'Database check constraint violation.',
        );

        final byMsg = SqliteException(
          extendedResultCode: 19,
          message: 'CHECK constraint failed: val > 0',
        );
        final mappedByMsg = mapDatabaseError(byMsg, operation: testOp);
        expect(mappedByMsg.failure, isA<StorageFailure>());
        expect(
          (mappedByMsg.failure as StorageFailure).reason,
          'Database check constraint violation.',
        );
      });

      test('maps NOT NULL constraint violation by code and by message', () {
        final byCode = SqliteException(
          extendedResultCode: SqliteExtendedCodes.constraintNotNull,
          message: 'error',
        );
        final mappedByCode = mapDatabaseError(byCode, operation: testOp);
        expect(mappedByCode.failure, isA<StorageFailure>());
        expect(
          (mappedByCode.failure as StorageFailure).reason,
          'Database not-null constraint violation.',
        );

        final byMsg = SqliteException(
          extendedResultCode: 19,
          message: 'NOT NULL constraint failed: expenses.title',
        );
        final mappedByMsg = mapDatabaseError(byMsg, operation: testOp);
        expect(mappedByMsg.failure, isA<StorageFailure>());
        expect(
          (mappedByMsg.failure as StorageFailure).reason,
          'Database not-null constraint violation.',
        );
      });

      test('maps UNIQUE and PRIMARY KEY constraint violation by code and by message', () {
        final byUniqueCode = SqliteException(
          extendedResultCode: SqliteExtendedCodes.constraintUnique,
          message: 'error',
        );
        final mappedByUnique = mapDatabaseError(byUniqueCode, operation: testOp);
        expect(mappedByUnique.failure, isA<StorageFailure>());
        expect(
          (mappedByUnique.failure as StorageFailure).reason,
          'Database unique constraint violation.',
        );

        final byPkCode = SqliteException(
          extendedResultCode: SqliteExtendedCodes.constraintPrimaryKey,
          message: 'error',
        );
        final mappedByPk = mapDatabaseError(byPkCode, operation: testOp);
        expect(mappedByPk.failure, isA<StorageFailure>());
        expect(
          (mappedByPk.failure as StorageFailure).reason,
          'Database unique constraint violation.',
        );

        final byMsg = SqliteException(
          extendedResultCode: 19,
          message: 'UNIQUE constraint failed: table.col',
        );
        final mappedByMsg = mapDatabaseError(byMsg, operation: testOp);
        expect(mappedByMsg.failure, isA<StorageFailure>());
        expect(
          (mappedByMsg.failure as StorageFailure).reason,
          'Database unique constraint violation.',
        );
      });

      test('maps generic SQLite errors to generic StorageFailure', () {
        final genericSqlite = SqliteException(extendedResultCode: 1, message: 'SQL logic error');
        final mapped = mapDatabaseError(genericSqlite, operation: testOp);

        expect(mapped.failure, isA<StorageFailure>());
        expect((mapped.failure as StorageFailure).reason, 'Database error occurred.');
      });
    });

    group('ArgumentError, FormatException and fallback mapping', () {
      test('maps ArgumentError to StorageFailure', () {
        final argError = ArgumentError('Invalid value');
        final mapped = mapDatabaseError(argError, operation: testOp);

        expect(mapped.failure, isA<StorageFailure>());
        expect((mapped.failure as StorageFailure).reason, 'Corrupt row data in database.');
      });

      test('maps FormatException to StorageFailure', () {
        const formatEx = FormatException('Bad date format');
        final mapped = mapDatabaseError(formatEx, operation: testOp);

        expect(mapped.failure, isA<StorageFailure>());
        expect((mapped.failure as StorageFailure).reason, 'Corrupt row data in database.');
      });

      test('maps unknown exception/error to UnexpectedFailure fallback', () {
        final unknown = StateError('Unknown state');
        final mapped = mapDatabaseError(unknown, operation: testOp);

        expect(mapped.failure, isA<UnexpectedFailure>());
        final failure = mapped.failure as UnexpectedFailure;
        expect(failure.message, 'Unexpected error during storage operation.');
        expect(failure.cause, unknown);
      });
    });

    group('runGuarded & runGuardedSync', () {
      test('runGuarded returns value on success', () async {
        final result = await runGuarded(operation: testOp, action: () async => 42);
        expect(result, 42);
      });

      test('runGuarded catches error and rethrows AppFailureException', () async {
        expect(
          () => runGuarded(
            operation: testOp,
            action: () async => throw SqliteException(
              extendedResultCode: SqliteExtendedCodes.constraintForeignKey,
              message: 'FOREIGN KEY',
            ),
            onForeignKeyViolation: () => const CategoryInUseFailure(categoryId: 'cat-test'),
          ),
          throwsA(
            isA<AppFailureException>().having(
              (e) => e.failure,
              'failure',
              equals(const CategoryInUseFailure(categoryId: 'cat-test')),
            ),
          ),
        );
      });

      test('runGuardedSync returns value on success', () {
        final result = runGuardedSync(operation: testOp, action: () => 'success');
        expect(result, 'success');
      });

      test('runGuardedSync catches error and rethrows AppFailureException', () {
        expect(
          () => runGuardedSync(
            operation: testOp,
            action: () => throw const FormatException('Bad data'),
          ),
          throwsA(
            isA<AppFailureException>().having((e) => e.failure, 'failure', isA<StorageFailure>()),
          ),
        );
      });
    });

    group('GuardedStreamExtension (Stream error confinement)', () {
      test('emits stream data unchanged', () async {
        final stream = Stream.fromIterable([1, 2, 3]).guardPersistenceErrors(operation: testOp);

        expect(await stream.toList(), [1, 2, 3]);
      });

      test('transforms technical stream errors into AppFailureException', () async {
        final controller = StreamController<int>();

        final guarded = controller.stream.guardPersistenceErrors(
          operation: testOp,
          onForeignKeyViolation: () => const CategoryInUseFailure(categoryId: 'cat-stream'),
        );

        final emitted = <int>[];
        Object? caughtError;

        guarded.listen(
          emitted.add,
          onError: (Object error) {
            caughtError = error;
          },
        );

        controller
          ..add(10)
          ..addError(
            SqliteException(
              extendedResultCode: SqliteExtendedCodes.constraintForeignKey,
              message: 'FOREIGN KEY',
            ),
          );
        await controller.close();

        await pumpEventQueue();

        expect(emitted, [10]);
        expect(caughtError, isA<AppFailureException>());
        expect(
          (caughtError! as AppFailureException).failure,
          equals(const CategoryInUseFailure(categoryId: 'cat-stream')),
        );
      });
    });
  });
}
