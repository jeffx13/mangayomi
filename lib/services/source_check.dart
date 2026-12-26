import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/services/m_extension_server.dart';
import 'package:mangayomi/eval/javascript/js_errors.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/http/source_answers.dart';
import 'package:mangayomi/services/source_workers.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/error_toast.dart';

/// What one source answered when asked for its first page.
class SourceCheckResult {
  const SourceCheckResult({
    required this.took,
    this.problem,
    this.status,
    this.detail,
  });

  /// Null when it listed titles.
  final SourceProblem? problem;

  /// The status of the answer that failed.
  final int? status;
  final Duration took;

  /// The first line of the error.
  final String? detail;

  static const slowAfter = Duration(seconds: 5);

  bool get slow => problem == null && took > slowAfter;

  Map<String, dynamic> toJson() => {
    'ms': took.inMilliseconds,
    'problem': ?problem?.name,
    'status': ?status,
    'detail': ?detail,
  };

  factory SourceCheckResult.fromJson(Map<String, dynamic> json) =>
      SourceCheckResult(
        took: Duration(milliseconds: json['ms'] as int? ?? 0),
        problem: SourceProblem.values.asNameMap()[json['problem']],
        status: json['status'] as int?,
        detail: json['detail'] as String?,
      );
}

/// Asks [source] for [call], `getPopular` or `getLatestUpdates`.
typedef AskSource = Future<MPages?> Function(Source source, String call);

Future<MPages?> _askSource(Source source, String call) {
  final proxyServer =
      MExtensionServerPlatform.forThisRun ??
      settingsRepository.currentOrNull?.androidProxyServer;
  return call == 'getPopular'
      ? sourceWorkers.getPopular(
          source: source,
          page: 1,
          proxyServer: proxyServer,
        )
      : sourceWorkers.getLatestUpdates(
          source: source,
          page: 1,
          proxyServer: proxyServer,
        );
}

/// Asks each source for its first page, a few at a time, and keeps what they
/// answered until the next check.
class SourceCheck extends ChangeNotifier {
  SourceCheck({
    this.ask = _askSource,
    this.limit = const Duration(seconds: 25),
  });

  final AskSource ask;

  /// How long one source may take.
  final Duration limit;

  static const atOnce = 3;

  bool get running => _running;
  bool _running = false;

  /// When the last check started.
  DateTime? get lastRun => _lastRun;
  DateTime? _lastRun;

  /// By source id.
  Map<int, SourceCheckResult> get results => _results;
  final _results = <int, SourceCheckResult>{};

  /// The sources waiting for their answer now.
  Set<int> get asking => _asking;
  final _asking = <int>{};

  /// How many sources the last check was to ask.
  int get total => _total;
  int _total = 0;

  int _run = 0;
  bool _loaded = false;

  /// Reads what the last check found, once.
  void load() {
    if (_loaded) return;
    _loaded = true;
    final stored = settingsRepository.currentOrNull?.sourceCheckReport;
    if (stored == null) return;
    try {
      final json = jsonDecode(stored) as Map<String, dynamic>;
      _lastRun = DateTime.fromMillisecondsSinceEpoch(json['at'] as int);
      (json['results'] as Map<String, dynamic>).forEach((id, result) {
        _results[int.parse(id)] = SourceCheckResult.fromJson(
          result as Map<String, dynamic>,
        );
      });
      _total = _results.length;
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'source_check');
    }
  }

  /// Checks [sources]. Does nothing while a check is running: no source is
  /// asked twice.
  Future<void> start(List<Source> sources) async {
    if (_running || sources.isEmpty) return;
    final run = ++_run;
    _loaded = true;
    _running = true;
    _lastRun = DateTime.now();
    _results.clear();
    _asking.clear();
    _total = sources.length;
    notifyListeners();
    final waiting = Queue.of(sources);
    Future<void> worker() async {
      while (run == _run && _running && waiting.isNotEmpty) {
        final source = waiting.removeFirst();
        _asking.add(source.id!);
        notifyListeners();
        final result = await _check(source);
        if (run != _run) return;
        _asking.remove(source.id);
        _results[source.id!] = result;
        // Answered after a stop: kept all the same.
        if (!_running) _save();
        notifyListeners();
      }
    }

    await Future.wait([for (var i = 0; i < atOnce; i++) worker()]);
    if (run != _run || !_running) return;
    _running = false;
    _save();
    notifyListeners();
  }

  /// Asks [source] once more; the others keep what they answered.
  Future<void> again(Source source) async {
    if (_running || !_asking.add(source.id!)) return;
    notifyListeners();
    final run = _run;
    final result = await _check(source);
    if (run != _run) return;
    _asking.remove(source.id);
    _results[source.id!] = result;
    _save();
    notifyListeners();
  }

  /// Asks no further source.
  void stop() {
    if (!_running) return;
    _running = false;
    _save();
    notifyListeners();
  }

  Future<SourceCheckResult> _check(Source source) async {
    final log = SourceRequestLog(quiet: true);
    final watch = Stopwatch()..start();
    try {
      final pages = await log
          .run(() async {
            try {
              return await ask(source, 'getPopular');
            } catch (e) {
              // A source without a Popular list is asked for its Latest.
              if (!isNotImplementedError('$e')) rethrow;
              return ask(source, 'getLatestUpdates');
            }
          })
          .timeout(limit);
      final listed = pages?.list.isNotEmpty ?? false;
      return SourceCheckResult(
        took: watch.elapsed,
        problem: listed ? null : sourceProblem(null, log),
        status: listed ? null : log.status,
      );
    } catch (e) {
      return SourceCheckResult(
        took: watch.elapsed,
        problem: sourceProblem(e, log),
        status: log.status,
        detail: errorToastMessage(e),
      );
    }
  }

  void _save() {
    final report = jsonEncode({
      'at': _lastRun!.millisecondsSinceEpoch,
      'results': {
        for (final MapEntry(:key, :value) in _results.entries)
          '$key': value.toJson(),
      },
    });
    unawaited(settingsRepository.update((s) => s.sourceCheckReport = report));
  }
}

/// The app's one check, which goes on while its page is closed.
SourceCheck sourceCheck = SourceCheck();
