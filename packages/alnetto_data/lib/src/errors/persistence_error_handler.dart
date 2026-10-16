import 'dart:async';

import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart';

/// SQLite constraint extended result codes for deterministic classification.
abstract final class SqliteExtendedCodes {
  /// Extended code for CHECK constraint violations.
  static const int constraintCheck = 275;

  /// Extended code for FOREIGN KEY constraint violations.
  static const int constraintForeignKey = 787;

  /// Extended code for NOT NULL constraint violations.
  static const int constraintNotNull = 1299;

  /// Extended code for PRIMARY KEY constraint violations.
  static const int constraintPrimaryKey = 1555;

  /// Extended code for TRIGGER constraint violations.
  static const int constraintTrigger = 1811;

  /// Extended code for UNIQUE constraint violations.
  static const int constraintUnique = 2067;
}

/// Maps any low-level database exception or runtime error into an [AppFailureException].
///
/// Ensures strict boundary error confinement ('docs/ARCHITECTURE.md' §7): technical exceptions
/// (`SqliteException`, `DriftWrappedException`) never cross the data layer boundary.
///
/// Privacy compliance ('docs/DEVELOPMENT_STANDARDS.md' §5): no sensitive user data
/// (amounts, titles, descriptions) is included in [StorageFailure.reason] or
/// [UnexpectedFailure.message]. Technical error details are preserved solely in `cause`.
AppFailureException mapDatabaseError(
  Object error, {
  required String operation,
  AppFailure Function()? onForeignKeyViolation,
  AppFailure? Function(Object? rootError)? customHandler,
}) {
  if (error is AppFailureException) {
    return error;
  }

  // Unwrap DriftWrappedException if present
  final root = (error is DriftWrappedException ? error.cause : null) ?? error;

  // Custom repository-specific hook (if provided)
  final customFailure = customHandler?.call(root);
  if (customFailure != null) {
    return AppFailureException(customFailure);
  }

  if (root is SqliteException) {
    final code = root.extendedResultCode;
    final msg = root.message.toUpperCase();

    final isForeignKey =
        code == SqliteExtendedCodes.constraintForeignKey || msg.contains('FOREIGN KEY');
    if (isForeignKey) {
      if (onForeignKeyViolation != null) {
        return AppFailureException(onForeignKeyViolation());
      }
      return AppFailureException(
        StorageFailure(
          operation: operation,
          reason: 'Database foreign key constraint violation.',
          cause: error,
        ),
      );
    }

    final isCheck = code == SqliteExtendedCodes.constraintCheck || msg.contains('CHECK');
    if (isCheck) {
      return AppFailureException(
        StorageFailure(
          operation: operation,
          reason: 'Database check constraint violation.',
          cause: error,
        ),
      );
    }

    final isNotNull = code == SqliteExtendedCodes.constraintNotNull || msg.contains('NOT NULL');
    if (isNotNull) {
      return AppFailureException(
        StorageFailure(
          operation: operation,
          reason: 'Database not-null constraint violation.',
          cause: error,
        ),
      );
    }

    final isUnique =
        code == SqliteExtendedCodes.constraintUnique ||
        code == SqliteExtendedCodes.constraintPrimaryKey ||
        msg.contains('UNIQUE') ||
        msg.contains('PRIMARY KEY');
    if (isUnique) {
      return AppFailureException(
        StorageFailure(
          operation: operation,
          reason: 'Database unique constraint violation.',
          cause: error,
        ),
      );
    }

    return AppFailureException(
      StorageFailure(operation: operation, reason: 'Database error occurred.', cause: error),
    );
  }

  // Convert corrupt row data or format errors into StorageFailure
  if (root is ArgumentError || root is FormatException) {
    return AppFailureException(
      StorageFailure(operation: operation, reason: 'Corrupt row data in database.', cause: error),
    );
  }

  return AppFailureException(
    UnexpectedFailure(message: 'Unexpected error during storage operation.', cause: error),
  );
}

/// Executes [action] asynchronously, catching any technical exception and
/// rethrowing an [AppFailureException].
Future<T> runGuarded<T>({
  required String operation,
  required Future<T> Function() action,
  AppFailure Function()? onForeignKeyViolation,
  AppFailure? Function(Object? rootError)? customHandler,
}) async {
  try {
    return await action();
  } catch (error) {
    throw mapDatabaseError(
      error,
      operation: operation,
      onForeignKeyViolation: onForeignKeyViolation,
      customHandler: customHandler,
    );
  }
}

/// Executes [action] synchronously, catching any technical exception and
/// rethrowing an [AppFailureException].
T runGuardedSync<T>({
  required String operation,
  required T Function() action,
  AppFailure Function()? onForeignKeyViolation,
  AppFailure? Function(Object? rootError)? customHandler,
}) {
  try {
    return action();
  } catch (error) {
    throw mapDatabaseError(
      error,
      operation: operation,
      onForeignKeyViolation: onForeignKeyViolation,
      customHandler: customHandler,
    );
  }
}

/// Extension on [Stream] ensuring technical errors are transformed into [AppFailureException]s.
extension GuardedStreamExtension<T> on Stream<T> {
  /// Guards stream errors by translating any technical failure into an [AppFailureException].
  Stream<T> guardPersistenceErrors({
    required String operation,
    AppFailure Function()? onForeignKeyViolation,
    AppFailure? Function(Object? rootError)? customHandler,
  }) {
    return transform(
      StreamTransformer<T, T>.fromHandlers(
        handleData: (data, sink) => sink.add(data),
        handleError: (error, stackTrace, sink) {
          final mapped = mapDatabaseError(
            error,
            operation: operation,
            onForeignKeyViolation: onForeignKeyViolation,
            customHandler: customHandler,
          );
          sink.addError(mapped, stackTrace);
        },
      ),
    );
  }
}
