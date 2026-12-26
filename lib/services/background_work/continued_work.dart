import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/utils/platform_utils.dart';

class _Task {
  _Task(this.done, this.total);

  int done;
  int total;

  DateTime moved = DateTime.now();

  bool accepted = false;
}

/// iOS 26's continued processing (ContinuedWork.swift). Where iOS has none or
/// refuses, the work pauses instead (AwayPause).
abstract final class ContinuedWork {
  static const channel = MethodChannel(
    'com.kodjodevf.mangayomi.continued_work',
  );

  /// iOS reports its Stop button and a stalled task alike: newer progress
  /// than this means the button.
  @visibleForTesting
  static var stalledAfter = const Duration(seconds: 30);

  /// [byPerson] is the card's Stop button.
  static void Function(BackgroundWorkKind kind, {required bool byPerson})?
  onEnded;

  static final _tasks = <BackgroundWorkKind, _Task>{};
  static bool _listening = false;

  static bool get isSupported => isIOS;

  /// Whether there is a task for [kind], taken or still asked for.
  static bool has(BackgroundWorkKind kind) => _tasks.containsKey(kind);

  static bool get active => _tasks.isNotEmpty;

  /// Whether iOS keeps the app running for [kind].
  static bool covers(BackgroundWorkKind kind) =>
      _tasks[kind]?.accepted ?? false;

  static Future<void> start(
    BackgroundWorkKind kind, {
    required String title,
    required String subtitle,
    required int done,
    required int total,
  }) async {
    if (!isSupported || has(kind)) return;
    _listen();
    final task = _tasks[kind] = _Task(done, total);
    var accepted = false;
    try {
      accepted =
          await channel.invokeMethod<bool>('start', {
            'kind': kind.name,
            'title': title,
            'subtitle': subtitle,
            'done': done,
            'total': total,
          }) ??
          false;
    } catch (_) {}
    if (accepted) {
      task.accepted = true;
    } else if (identical(_tasks[kind], task)) {
      _tasks.remove(kind);
    }
  }

  static Future<void> update(
    BackgroundWorkKind kind, {
    required String title,
    required String subtitle,
    required int done,
    required int total,
  }) async {
    final task = _tasks[kind];
    if (task == null) return;
    if (task.done != done || task.total != total) {
      task
        ..done = done
        ..total = total
        ..moved = DateTime.now();
    }
    await _call('update', {
      'kind': kind.name,
      'title': title,
      'subtitle': subtitle,
      'done': done,
      'total': total,
    });
  }

  static Future<void> end(BackgroundWorkKind kind) async {
    if (_tasks.remove(kind) == null) return;
    await _call('end', {'kind': kind.name});
  }

  static Future<void> _call(String method, Object arguments) async {
    try {
      await channel.invokeMethod<void>(method, arguments);
    } catch (_) {}
  }

  static void _listen() {
    if (_listening) return;
    _listening = true;
    channel.setMethodCallHandler((call) async {
      if (call.method != 'ended') return;
      final kind = BackgroundWorkKind.values.asNameMap()[call.arguments];
      final task = _tasks.remove(kind);
      if (kind == null || task == null) return;
      onEnded?.call(
        kind,
        byPerson: DateTime.now().difference(task.moved) < stalledAfter,
      );
    });
  }
}
