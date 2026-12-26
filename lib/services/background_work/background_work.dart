import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/utils/app_identity.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/background_work/continued_work.dart';
import 'package:mangayomi/services/background_work/foreground_service.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/platform_utils.dart';

enum BackgroundWorkKind {
  download,
  libraryUpdate,
  restore,
  sync,

  /// An audiobook is listened to for its text, which iOS 26 may keep going.
  listen,

  /// A TV plays the video, and may load it through the app.
  cast;

  String? get stopAction => switch (this) {
    download => 'cancel_downloads',
    libraryUpdate => 'stop_library_update',
    restore || sync || cast || listen => null,
  };
}

class BackgroundWorkProgress {
  const BackgroundWorkProgress({
    this.done = 0,
    this.total = 0,
    this.current,
    this.detail,
  });

  /// Items finished out of [total]; 0 of 0 when there is no count.
  final int done;
  final int total;

  /// How far the item in progress is, 0 to 1.
  final double? current;

  /// Left out when the notification's content is hidden.
  final String? detail;
}

/// One notification and foreground service for all background work, redrawn at
/// most every [_updateInterval].
abstract final class BackgroundWork {
  static const _updateInterval = Duration(milliseconds: 500);

  static final _work = <BackgroundWorkKind, BackgroundWorkProgress>{};
  static DateTime? _lastUpdate;
  static (String, String)? _lastShown;

  static void Function(String action)? onAction;

  static bool isRunning(BackgroundWorkKind kind) => _work.containsKey(kind);

  /// So a caller can skip working out progress that would be dropped.
  static bool get wantsReport =>
      (ForegroundService.isSupported || ContinuedWork.active) &&
      _work.isNotEmpty &&
      (_lastUpdate == null ||
          DateTime.now().difference(_lastUpdate!) >= _updateInterval);

  static bool get showsDetail =>
      !(settingsRepository.currentOrNull?.hideNotificationContent ?? false);

  /// iOS's grant of time to finish, from the first work to the last.
  static Future<String?>? _iosTask;

  /// What the person started, which iOS 26 may keep going.
  static final _asked = <BackgroundWorkKind>{};

  /// iOS takes the request only for what the person started.
  static void startedByPerson(BackgroundWorkKind kind) {
    if (!ContinuedWork.isSupported) return;
    _asked.add(kind);
    _continue(kind);
  }

  static void _continue(BackgroundWorkKind kind) {
    final progress = _work[kind];
    if (progress == null || !_asked.contains(kind)) return;
    final (title, subtitle, done, total) = _card(kind, progress);
    unawaited(
      ContinuedWork.start(
        kind,
        title: title,
        subtitle: subtitle,
        done: done,
        total: total,
      ),
    );
  }

  /// Progress in thousandths of an item, so the current one moves the card.
  static (String, String, int, int) _card(
    BackgroundWorkKind kind,
    BackgroundWorkProgress progress,
  ) {
    final total = (progress.total > 0 ? progress.total : 1) * 1000;
    final done =
        progress.done * 1000 +
        ((progress.current ?? 0).clamp(0, 1) * 1000).floor();
    final (title, subtitle) = localizedMessage(
      (l10n) => (
        _label(l10n, kind),
        backgroundWorkText(l10n, {kind: progress}, showDetail: showsDetail),
      ),
    );
    return (title, subtitle, done.clamp(0, total), total);
  }

  static void begin(BackgroundWorkKind kind) {
    if (isIOS) {
      if (_work.isEmpty) _iosTask = beginIosBackgroundTask(appName);
      _work[kind] = const BackgroundWorkProgress();
      _continue(kind);
      return;
    }
    if (!ForegroundService.isSupported || _work.containsKey(kind)) return;
    final first = _work.isEmpty;
    _work[kind] = const BackgroundWorkProgress();
    final (title, text) = _content();
    if (first) {
      _lastShown = (title, text);
      ForegroundService.start(
        channelName: localizedMessage((l10n) => l10n.background_work),
        title: title,
        text: text,
        buttons: _buttons(),
        callback: backgroundWorkTaskCallback,
      );
    } else {
      _show(force: true);
    }
  }

  /// A grant that expired on an earlier trip away is over for good.
  static void renewIosTask() {
    if (!isIOS || _work.isEmpty) return;
    final previous = _iosTask;
    _iosTask = beginIosBackgroundTask(appName);
    // Returned only once the new one is held, so there's no gap.
    if (previous != null) {
      unawaited(_iosTask!.then((_) => previous.then(endIosBackgroundTask)));
    }
  }

  static void report(BackgroundWorkKind kind, BackgroundWorkProgress progress) {
    if (!_work.containsKey(kind)) return;
    _work[kind] = progress;
    if (ForegroundService.isSupported) return _show();
    if (!ContinuedWork.has(kind)) return;
    _lastUpdate = DateTime.now();
    final (title, subtitle, done, total) = _card(kind, progress);
    unawaited(
      ContinuedWork.update(
        kind,
        title: title,
        subtitle: subtitle,
        done: done,
        total: total,
      ),
    );
  }

  static void end(BackgroundWorkKind kind) {
    if (_work.remove(kind) == null) return;
    if (isIOS) {
      _asked.remove(kind);
      unawaited(ContinuedWork.end(kind));
      if (_work.isEmpty) unawaited(_iosTask?.then(endIosBackgroundTask));
      return;
    }
    if (_work.isEmpty) {
      _lastUpdate = null;
      _lastShown = null;
      ForegroundService.stop();
    } else {
      _show(force: true);
    }
  }

  static void handleAction(Object? action) {
    if (action is String) onAction?.call(action);
  }

  static void _show({bool force = false}) {
    final now = DateTime.now();
    if (!force &&
        _lastUpdate != null &&
        now.difference(_lastUpdate!) < _updateInterval) {
      return;
    }
    _lastUpdate = now;
    final content = _content();
    if (!force && content == _lastShown) return;
    _lastShown = content;
    ForegroundService.update(
      title: content.$1,
      text: content.$2,
      buttons: _buttons(),
    );
  }

  static (String, String) _content() => localizedMessage(
    (l10n) => (
      backgroundWorkTitle(l10n, _work.keys),
      backgroundWorkText(l10n, _work, showDetail: showsDetail),
    ),
  );

  static List<NotificationButton> _buttons() => localizedMessage(
    (l10n) => [
      for (final kind in _work.keys)
        if (kind.stopAction case final action?)
          NotificationButton(
            id: action,
            text: switch (kind) {
              BackgroundWorkKind.download => l10n.background_cancel_downloads,
              _ => l10n.background_stop_update,
            },
          ),
    ],
  );
}

String _label(AppLocalizations l10n, BackgroundWorkKind kind) => switch (kind) {
  BackgroundWorkKind.download => l10n.background_downloading,
  BackgroundWorkKind.libraryUpdate => l10n.background_updating_library,
  BackgroundWorkKind.restore => l10n.background_restoring,
  BackgroundWorkKind.sync => l10n.background_syncing,
  BackgroundWorkKind.cast => l10n.background_casting,
  BackgroundWorkKind.listen => l10n.background_listening,
};

String backgroundWorkTitle(
  AppLocalizations l10n,
  Iterable<BackgroundWorkKind> kinds,
) => kinds.map((kind) => _label(l10n, kind)).join(' · ');

/// `5 / 12 · 42%`, then what is being worked on unless [showDetail] is off.
String backgroundWorkText(
  AppLocalizations l10n,
  Map<BackgroundWorkKind, BackgroundWorkProgress> work, {
  required bool showDetail,
}) {
  final lines = <String>[];
  for (final MapEntry(key: kind, value: progress) in work.entries) {
    final parts = [
      if (work.length > 1) _label(l10n, kind),
      if (progress.total > 0) '${progress.done} / ${progress.total}',
      if (progress.current case final current?)
        '${(current.clamp(0, 1) * 100).floor()}%',
      if (showDetail && (progress.detail?.isNotEmpty ?? false))
        progress.detail!,
    ];
    if (parts.isNotEmpty) lines.add(parts.join(' · '));
  }
  return lines.isEmpty ? l10n.background_work_in_progress : lines.join('\n');
}

/// Runs in the service's own isolate.
@pragma('vm:entry-point')
void backgroundWorkTaskCallback() {
  FlutterForegroundTask.setTaskHandler(_NotificationRelay());
}

class _NotificationRelay extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onNotificationButtonPressed(String id) =>
      FlutterForegroundTask.sendDataToMain(id);

  @override
  void onNotificationPressed() => FlutterForegroundTask.launchApp();
}

const _iosBackgroundTask = MethodChannel(
  'com.kodjodevf.mangayomi.background_task',
);

/// iOS takes the time back once it runs out. Null off iOS, or with none given.
Future<String?> beginIosBackgroundTask(String name) async {
  if (!Platform.isIOS) return null;
  try {
    return await _iosBackgroundTask.invokeMethod<String>('begin', {
      'name': name,
    });
  } catch (_) {
    return null;
  }
}

Future<void> endIosBackgroundTask(String? handle) async {
  if (handle == null) return;
  try {
    await _iosBackgroundTask.invokeMethod<void>('end', {'identifier': handle});
  } catch (_) {}
}
