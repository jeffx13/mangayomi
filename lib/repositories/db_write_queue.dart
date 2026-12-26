import 'dart:async';

import 'package:async/async.dart' show StreamGroup;
import 'package:isar_community/isar.dart';

class DbWriteQueue {
  /// The newest write that is not done yet.
  Future<void>? _last;

  // One write at a time, or they overlap in Isar's transaction lock.
  Future<T> run<T>(FutureOr<T> Function() body) {
    final result =
        _last?.then((_) => body()) ?? Future<T>.microtask(() => body());
    final done = _last = result.then<void>((_) {}, onError: (_) {});
    done.then((_) {
      if (_last == done) _last = null;
    });
    return result;
  }

  /// [changes] of a watcher made just now. Isar tells it nothing of a write
  /// that had begun when it came, so it hears once more when that is done.
  Stream<void> heard(Stream<void> changes) => switch (_last) {
    null => changes,
    final writing => StreamGroup.merge([changes, Stream.fromFuture(writing)]),
  };
}

// Only the main isolate: the workers' own Isar is not covered.
final dbWriteQueue = DbWriteQueue();

extension LiveQuery<OBJ, R> on QueryBuilder<OBJ, R, QQueryOperations> {
  /// What is found, now and after each change.
  Stream<List<R>> live() {
    final query = build();
    return dbWriteQueue
        .heard(query.watchLazy(fireImmediately: true))
        .asyncMap((_) => query.findAll());
  }
}
