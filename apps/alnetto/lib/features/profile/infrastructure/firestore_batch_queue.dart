import 'package:cloud_firestore/cloud_firestore.dart';

sealed class _BatchOp {
  const _BatchOp(this.ref);

  final DocumentReference<Map<String, dynamic>> ref;
}

final class _SetOp extends _BatchOp {
  const _SetOp(super.ref, this.data, this.options);

  final Map<String, Object?> data;
  final SetOptions? options;
}

final class _UpdateOp extends _BatchOp {
  const _UpdateOp(super.ref, this.data);

  final Map<String, Object?> data;
}

final class _DeleteOp extends _BatchOp {
  const _DeleteOp(super.ref);
}

/// Queues Firestore write operations and commits them in bounded [WriteBatch] chunks.
final class FirestoreBatchQueue {
  /// Maximum number of operations committed per Firestore [WriteBatch] (limit is 500).
  static const int defaultMaxOpsPerBatch = 400;

  final List<_BatchOp> _ops = [];

  /// Total number of queued write operations.
  int get length => _ops.length;

  /// Whether no write operations are queued.
  bool get isEmpty => _ops.isEmpty;

  /// Enqueues a `set` operation on [ref].
  void set(
    DocumentReference<Map<String, dynamic>> ref,
    Map<String, Object?> data, [
    SetOptions? options,
  ]) {
    _ops.add(_SetOp(ref, data, options));
  }

  /// Enqueues an `update` operation on [ref].
  void update(DocumentReference<Map<String, dynamic>> ref, Map<String, Object?> data) {
    _ops.add(_UpdateOp(ref, data));
  }

  /// Enqueues a `delete` operation on [ref].
  void delete(DocumentReference<Map<String, dynamic>> ref) {
    _ops.add(_DeleteOp(ref));
  }

  /// Commits all queued operations sequentially in chunks of at most [maxOpsPerBatch].
  ///
  /// Returns the number of committed batches.
  Future<int> commitChunked(
    FirebaseFirestore firestore, {
    int maxOpsPerBatch = defaultMaxOpsPerBatch,
  }) async {
    if (_ops.isEmpty) return 0;

    var committedBatches = 0;
    for (var i = 0; i < _ops.length; i += maxOpsPerBatch) {
      final end = (i + maxOpsPerBatch < _ops.length) ? i + maxOpsPerBatch : _ops.length;
      final batch = firestore.batch();
      for (var j = i; j < end; j++) {
        switch (_ops[j]) {
          case _SetOp(:final ref, :final data, :final options):
            batch.set(ref, data, options);
          case _UpdateOp(:final ref, :final data):
            batch.update(ref, data);
          case _DeleteOp(:final ref):
            batch.delete(ref);
        }
      }
      await batch.commit();
      committedBatches++;
    }
    return committedBatches;
  }
}
