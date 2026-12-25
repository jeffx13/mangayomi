import 'dart:async';

/// The downloads since the queue was last empty. Once it is empty again, those
/// that failed are tried once more by themselves; what still fails is told.
class DownloadRound {
  DownloadRound({
    required this.queueEmpty,
    required this.stillFailed,
    this.pause = const Duration(seconds: 10),
  });

  final Future<bool> Function() queueEmpty;

  /// Whether a download that failed still stands so: one cancelled, or queued
  /// again by hand, does not.
  final bool Function(int id) stillFailed;

  /// How long a failure has to pass before the second try.
  final Duration pause;

  final _done = <int>{};
  final _failed = <int>{};
  final _retried = <int>{};
  Timer? _waiting;

  /// Whether [id] is on its second try, whose failure the summary tells.
  bool isRetry(int id) => _retried.contains(id);

  void succeeded(int id) {
    _done.add(id);
    _failed.remove(id);
  }

  void failed(int id) => _failed.add(id);

  /// Looks whether the round is over, after a download ended.
  Future<void> settle({
    required void Function(List<int> ids) retry,
    required void Function(int done, List<int> failed) tell,
  }) async {
    if (!await queueEmpty() || _waiting != null) return;
    final still = [..._failed.where(stillFailed)];
    final fresh = [
      for (final id in still)
        if (_retried.add(id)) id,
    ];
    if (fresh.isNotEmpty) {
      _waiting = Timer(pause, () {
        _waiting = null;
        final ids = [...fresh.where(stillFailed)];
        ids.isEmpty ? settle(retry: retry, tell: tell) : retry(ids);
      });
      return;
    }
    final done = _done.length;
    _done.clear();
    _failed.clear();
    _retried.clear();
    if (still.isNotEmpty) tell(done, still);
  }
}
