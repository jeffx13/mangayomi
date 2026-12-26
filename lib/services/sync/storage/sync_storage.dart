// A storage that only keeps files, in the app's own folder of it.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:mangayomi/services/sync/sync_transport.dart';

/// Paths are relative to the app's folder, with `/` between their parts. One
/// that can't be reached throws `SyncHostUnreachable`, one that answers no
/// [StorageRefused].
abstract interface class SyncStorage {
  /// The files in [folder]; none while it isn't there.
  Future<List<StorageFile>> list(String folder);

  Future<Uint8List> read(String path);

  /// Makes the folders on the way.
  Future<void> write(String path, Uint8List bytes);

  /// Takes the place of what is at [to].
  Future<void> move(String from, String to);

  /// Nothing to do when it isn't there.
  Future<void> delete(String path);

  /// Every file in [folder] and the folders below it, named by its path from
  /// there.
  Future<List<StorageFile>> listAll(String folder);

  /// [write] of a file of any size, taken from [from] as it goes.
  Future<void> upload(String path, File from);

  /// [read] into [to]. Completing [cancel] ends it with [StorageCancelled].
  Future<void> download(
    String path,
    File to, {
    void Function(int got, int? total)? onProgress,
    Future<void>? cancel,
  });
}

class StorageCancelled implements Exception {
  const StorageCancelled();
}

/// Writes [stream] into [to], as [SyncStorage.download] does.
Future<void> saveStream(
  Stream<List<int>> stream,
  File to, {
  int? total,
  void Function(int got, int? total)? onProgress,
  Future<void>? cancel,
  Duration idle = const Duration(seconds: 60),
}) async {
  final done = Completer<void>();
  final file = to.openSync(mode: FileMode.write);
  var got = 0;
  late final StreamSubscription<List<int>> data;
  void end([Object? error]) {
    if (done.isCompleted) return;
    error == null ? done.complete() : done.completeError(error);
  }

  data = stream
      .timeout(idle)
      .listen(
        (bytes) {
          try {
            file.writeFromSync(bytes);
          } catch (error) {
            return end(error);
          }
          got += bytes.length;
          onProgress?.call(got, total);
        },
        // The connection went, or the file could not be written.
        onError: (Object error) => end(SyncHostUnreachable(error)),
        onDone: () => end(
          total != null && got < total
              ? SyncHostUnreachable('cut off at $got of $total')
              : null,
        ),
        cancelOnError: true,
      );
  unawaited(cancel?.then((_) => end(const StorageCancelled())));
  try {
    await done.future;
  } finally {
    unawaited(data.cancel());
    file.closeSync();
  }
}

class StorageFile {
  const StorageFile(this.name, {this.size = 0, this.modified});

  final String name;
  final int size;
  final DateTime? modified;
}

/// What a storage that answered has against a request.
enum StorageProblem {
  /// Its certificate is not one this device trusts.
  certificate,
  signIn,
  forbidden,
  notFound,

  /// Something answers there, but keeps no files this way.
  notStorage,
  conflict,
  locked,
  full,

  /// The sign-in is no longer taken: to be done again.
  expired,

  /// The sign-in was left or did not finish.
  notSignedIn,

  /// It asks to slow down.
  busy,
  other,
}

class StorageRefused implements Exception {
  const StorageRefused(this.problem, [this.status]);

  final StorageProblem problem;

  /// The HTTP status, where there was one.
  final int? status;

  @override
  String toString() =>
      'StorageRefused: ${problem.name}${status == null ? '' : ' ($status)'}';
}
