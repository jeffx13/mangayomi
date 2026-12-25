import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:path/path.dart' as p;

/// What a maintainer needs of an error, and nothing about what was read.
@immutable
class CrashReport {
  const CrashReport({
    required this.time,
    required this.source,
    required this.error,
    this.stack,
    this.screen,
    this.occurrences = 1,
  });

  /// When it was caught, local time.
  final DateTime time;

  /// Which of the app's error handlers caught it, e.g. `FlutterError`.
  final String source;

  /// The exception, already redacted.
  final String error;

  /// The stack, already redacted and trimmed. Null when there wasn't one.
  final String? stack;

  /// The route the app was on, e.g. `/mangaDetail`. Null before the first
  /// navigation.
  final String? screen;

  /// How many identical errors were folded into this entry.
  final int occurrences;

  LikelyCause? get likelyCause => LikelyCause.of(error);

  /// The first line of [error], which is the part worth putting in a title.
  String get summary {
    final line = error.split('\n').first.trim();
    return line.length <= 120 ? line : '${line.substring(0, 117)}...';
  }

  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'source': source,
    'error': error,
    if (stack != null) 'stack': stack,
    if (screen != null) 'screen': screen,
    if (occurrences > 1) 'occurrences': occurrences,
  };

  static CrashReport? fromJson(Map<String, dynamic> json) {
    final time = DateTime.tryParse(json['time'] as String? ?? '');
    final error = json['error'] as String?;
    if (time == null || error == null) return null;
    return CrashReport(
      time: time,
      source: json['source'] as String? ?? 'unknown',
      error: error,
      stack: json['stack'] as String?,
      screen: json['screen'] as String?,
      occurrences:
          (json['occurrences'] is int && (json['occurrences'] as int) > 0)
          ? json['occurrences'] as int
          : 1,
    );
  }
}

/// What the errors this app makes often enough to name usually come from: a
/// guess, presented as one.
enum LikelyCause {
  browserCheck,
  network,
  timeout,
  certificate,
  nestedWrite,
  database,
  file,
  image,
  unsupported,
  assumption;

  /// The likely cause of [error], or null for one without a known shape.
  static LikelyCause? of(String error) {
    final e = error.toLowerCase();
    bool says(List<String> words) => words.any(e.contains);
    if (says(const ['cloudflare', 'ddos-guard'])) return browserCheck;
    if (says(const [
      'socketexception',
      'failed host lookup',
      'connection closed',
      'connection refused',
    ])) {
      return network;
    }
    if (says(const ['timeoutexception', 'timed out'])) return timeout;
    if (says(const ['handshakeexception', 'certificate'])) return certificate;
    if (says(const ['isarerror'])) {
      return says(const ['transaction']) ? nestedWrite : database;
    }
    if (says(const ['filesystemexception', 'permission denied'])) return file;
    if (e.contains('failed to load') && e.contains('http')) return image;
    if (says(const ['unimplementederror'])) return unsupported;
    if (says(const ['rangeerror', 'null check operator'])) return assumption;
    return null;
  }

  String text(AppLocalizations l10n) => switch (this) {
    browserCheck => l10n.error_cause_browser_check,
    network => l10n.error_cause_network,
    timeout => l10n.error_cause_timeout,
    certificate => l10n.error_cause_certificate,
    nestedWrite => l10n.error_cause_nested_write,
    database => l10n.error_cause_database,
    file => l10n.error_cause_file,
    image => l10n.error_cause_image,
    unsupported => l10n.error_cause_unsupported,
    assumption => l10n.error_cause_assumption,
  };
}

/// Failures of the network, not of the app: recorded, but no banner and no bug
/// report, though they reach FlutterError.onError.
bool isExpectedFailure(Object error) {
  final text = error.toString().toLowerCase();
  return text.contains('failed to load http') ||
      text.contains('failed to load data:image') ||
      text.contains('networkimageloadexception') ||
      text.contains('socketexception') ||
      text.contains('failed host lookup') ||
      text.contains('no such host is known') ||
      text.contains('name or service not known') ||
      text.contains('temporary failure in name resolution') ||
      text.contains('network is unreachable') ||
      text.contains('connection closed') ||
      text.contains('connection reset') ||
      text.contains('connection refused') ||
      text.contains('connection aborted') ||
      text.contains('broken pipe') ||
      text.contains('timeoutexception') ||
      text.contains('timed out') ||
      text.contains('handshakeexception') ||
      text.contains('cloudflare') ||
      text.contains('ddos-guard') ||
      // What a half-downloaded or non-image response decodes to.
      text.contains('could not decompress image') ||
      text.contains('invalid image data') ||
      text.contains('could not instantiate image codec') ||
      text.contains('imagecodecexception') ||
      // The Rust HTTP stack's transport errors.
      text.contains('rhttpunknownexception') ||
      text.contains('hyper_util') ||
      RegExp(r'(?:http\s*)?status(?:\s*code)?\s*[:=]?\s*[45]\d\d')
          .hasMatch(text);
}

/// Whether an extension raised it: its bug belongs to its repository. d4rt
/// prefixes "Runtime Error:".
bool isExtensionFailure(Object error, {String? source, String? stack}) {
  final text = error.toString();
  final stackText = stack ?? '';
  return source == 'updateMangaDetail' ||
      stackText.contains('package:mangayomi/eval/') ||
      stackText.contains('package:d4rt/') ||
      stackText.contains('package:flutter_qjs/') ||
      // d4rt, the Dart interpreter
      text.startsWith('Runtime Error:') ||
      text.startsWith('SourceCodeException:') ||
      text.startsWith('JavaScriptError:') ||
      text.startsWith('JSException:') ||
      text.contains('Native error during bridged method call') ||
      text.contains('Undefined property or method') ||
      // Mihon extensions are Kotlin and name their JVM package.
      text.contains('eu.kanade.tachiyomi.extension') ||
      text.contains("is required for type with serial name") ||
      // LNReader plugins.
      text.contains('returned a novel with no path');
}

enum CrashReportScope { app, extension, external }

/// Source tag and stack count too: a FormatException from a source's details is
/// the extension's.
CrashReportScope crashReportScope(CrashReport report) {
  if (isExtensionFailure(
    report.error,
    source: report.source,
    stack: report.stack,
  )) {
    return CrashReportScope.extension;
  }
  if (isExpectedFailure(report.error)) return CrashReportScope.external;
  return CrashReportScope.app;
}

/// Only what an app fix could cure gets a bug button.
bool isReportableFailure(CrashReport report) =>
    crashReportScope(report) == CrashReportScope.app;

/// The first line with digits flattened, so two runs of one fault match.
String fingerprintOf(Object error) {
  final first = error.toString().split('\n').first.trim();
  return first.replaceAll(RegExp(r'\d+'), '#').toLowerCase();
}

/// URLs keep their host alone, home folders become `~`, and paths in the app's
/// storage go whole, as their folders are titles.
String redact(String text) {
  var out = text.replaceAllMapped(
    RegExp(r'https?://(?:[^\s/@"\)]*@)?([^\s/"\)]+)(/[^\s"\)]*)?'),
    (m) => 'https://${m.group(1)}/...',
  );
  out = out.replaceAll(RegExp(r'/(?:Users|home)/[^/\s]+'), '~');
  out = out.replaceAll(
    RegExp(r'[A-Z]:\\Users\\[^\\\s]+', caseSensitive: false),
    '~',
  );
  out = out.replaceAll(
    RegExp(
      r'/(?:storage|sdcard|mnt|data/user|data/data|var/mobile|var/containers'
      r'|private/var)\b[^\n"\x27\)]*',
    ),
    '~',
  );
  // A cookie header carries several `;`-separated pairs.
  out = out.replaceAllMapped(
    RegExp(r'''(cookie)(["']?\s*[:=]\s*)([^\n"'}]+)''', caseSensitive: false),
    (m) => '${m.group(1)}${m.group(2)}<removed>',
  );
  // Anything else that looks like a credential, in a header dump or a query.
  out = out.replaceAllMapped(
    RegExp(
      r'(authorization|token|api[_-]?key|password|secret)'
      r'''(["']?\s*[:=]\s*["']?)((?:(?:bearer|basic)\s+)?[^\s,;"'}\)]+)''',
      caseSensitive: false,
    ),
    (m) => '${m.group(1)}${m.group(2)}<removed>',
  );
  return out;
}

/// On for everyone, unlike the verbose log: at most [_max] caught errors, which
/// leave the device only if the reader sends them.
class CrashReports {
  CrashReports._();

  static const _max = 10;
  static const _fileName = 'crash_reports.json';

  static final List<CrashReport> _reports = [];

  /// Fingerprints a report was opened for, so the same fault is not filed
  /// twice.
  static final Set<String> _reported = {};

  /// Errors raised before [init] has found the storage.
  static final List<CrashReport> _pending = [];
  static File? _file;
  static String? _screen;
  static bool _loaded = false;

  /// The route the app is on, fed by [recordCrashScreen].
  static set screen(String? value) => _screen = value;

  static final ValueNotifier<int> _count = ValueNotifier(0);

  /// How many reports there are to send, for a badge that follows them.
  static ValueListenable<int> get count => _count;

  /// Everything kept, newest last.
  static List<CrashReport> get reports => List.unmodifiable(_reports);

  /// The most recent error, or null when nothing has gone wrong.
  static CrashReport? get latest => _reports.isEmpty ? null : _reports.last;

  static Future<void> init(Directory? directory) {
    final future = _init(directory);
    _ready = future;
    return future;
  }

  /// So that a question whether there is something to report waits for what
  /// earlier runs recorded.
  static Future<void> get ready => _ready ?? Future.value();
  static Future<void>? _ready;

  static Future<void> _init(Directory? directory) async {
    if (directory == null) return;
    _file = File(p.join(directory.path, _fileName));
    final loaded = <CrashReport>[];
    try {
      if (await _file!.exists()) {
        final decoded = jsonDecode(await _file!.readAsString());
        // Earlier builds wrote a bare list. Read it rather than throwing the
        // reader's history away on upgrade.
        final entries = decoded is List
            ? decoded
            : (decoded is Map ? decoded['reports'] as List? : null) ?? const [];
        for (final entry in entries) {
          if (entry is! Map) continue;
          final report = CrashReport.fromJson(Map<String, dynamic>.from(entry));
          if (report != null) _recordOccurrence(loaded, report);
        }
        if (decoded is Map) {
          for (final f in (decoded['reported'] as List?) ?? const []) {
            if (f is String) _reported.add(f);
          }
        }
      }
    } catch (_) {
      // A corrupt file is not worth a crash inside the crash reporter.
      loaded.clear();
    }
    // Errors raised while the file was read are already in _reports; they
    // are newer than the file, so they go after it.
    _reports
      ..clear()
      ..addAll(loaded);
    final hadPending = _pending.isNotEmpty;
    for (final report in _pending) {
      _recordOccurrence(_reports, report);
    }
    _pending.clear();
    _loaded = true;
    _trim();
    _recount();
    if (hadPending) _flush();
  }

  static void _recount() =>
      _count.value = _reports.where(isReportableFailure).length;

  /// Called from error handlers, so it must neither throw nor await.
  static void record({
    required String source,
    required Object error,
    StackTrace? stack,
    String? screen,
  }) {
    try {
      final report = CrashReport(
        time: DateTime.now(),
        source: source,
        error: redact(error.toString()),
        stack: stack == null ? null : _trimStack(redact(stack.toString())),
        // A native crash is reported on the launch after it happened, so it
        // has to say where it was rather than where we are now.
        screen: screen ?? _screen,
      );
      final isNew = _recordOccurrence(_reports, report);
      if (!_loaded) _recordOccurrence(_pending, report);
      _trim();
      _recount();
      // A new error is written at once, in case it is the last thing the
      // process does; a repeat only moves a count, which can wait.
      if (!_loaded) return;
      isNew ? _flush() : _flushSoon();
    } catch (_) {}
  }

  /// Whether this fault has already been sent somewhere.
  static bool wasReported(CrashReport report) =>
      _reported.contains(fingerprintOf(report.error));

  /// Records that the reader opened a report for this fault.
  static void markReported(CrashReport report) {
    _reported.add(fingerprintOf(report.error));
    _flush();
  }

  /// Throws everything away, at the reader's request.
  static void clear() {
    _reports.clear();
    _pending.clear();
    _count.value = 0;
    _flush();
  }

  /// Puts the reporter back to how a fresh process finds it. All of this is
  /// process-global, so a test that wants a second launch has to say so.
  @visibleForTesting
  static void resetForTest() {
    _reports.clear();
    _pending.clear();
    _reported.clear();
    _flushTimer?.cancel();
    _flushTimer = null;
    _file = null;
    _screen = null;
    _loaded = false;
    _ready = null;
    _count.value = 0;
  }

  static void _trim() {
    if (_reports.length > _max) {
      _reports.removeRange(0, _reports.length - _max);
    }
  }

  /// A repeat updates its entry instead of filling the history; returns whether
  /// [report] is a new one.
  static bool _recordOccurrence(List<CrashReport> reports, CrashReport report) {
    final existingIndex = reports.indexWhere(
      (existing) =>
          existing.source == report.source &&
          existing.screen == report.screen &&
          existing.error == report.error,
    );
    if (existingIndex == -1) {
      reports.add(report);
      return true;
    }

    final existing = reports.removeAt(existingIndex);
    reports.add(
      CrashReport(
        time: report.time,
        source: report.source,
        error: report.error,
        stack: report.stack ?? existing.stack,
        screen: report.screen,
        occurrences: existing.occurrences + report.occurrences,
      ),
    );
    return false;
  }

  static Timer? _flushTimer;

  /// Coalesces a burst of repeats (failing covers, a retry loop) into one
  /// write instead of a synced write on the UI isolate for each.
  static void _flushSoon() {
    _flushTimer ??= Timer(const Duration(seconds: 2), _flush);
  }

  static void _flush() {
    _flushTimer?.cancel();
    _flushTimer = null;
    final file = _file;
    if (file == null) return;
    try {
      file.writeAsStringSync(
        jsonEncode({
          'reports': _reports.map((e) => e.toJson()).toList(),
          'reported': _reported.toList(),
        }),
        flush: true,
      );
    } catch (_) {}
  }

  /// Keeps the frames that point at this app plus a little context. A full
  /// stack is mostly framework frames and does not fit in a prefilled issue.
  static String _trimStack(String stack) {
    const maxLines = 24;
    final lines = stack.split('\n');
    if (lines.length <= maxLines) return stack.trim();
    return [
      ...lines.take(maxLines),
      '... ${lines.length - maxLines} more frames',
    ].join('\n').trim();
  }
}
