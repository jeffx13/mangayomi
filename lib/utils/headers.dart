import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:mangayomi/eval/http_response_extensions.dart';
import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/providers/general_state_provider.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/source_code_errors.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'headers.g.dart';

/// Computing them starts an extension's runtime. A null stands for headers
/// forgotten.
final _sourceHeadersCache = <String, Map<String, String>?>{};

final _forgotten = StreamController<int?>.broadcast(sync: true);

/// Drops the headers kept for source [sourceId], or for all of them: a
/// source's settings can change its headers.
void forgetSourceHeaders([int? sourceId]) {
  _sourceHeadersCache.updateAll(
    (key, headers) =>
        sourceId == null || key.startsWith('$sourceId|') ? null : headers,
  );
  _forgotten.add(sourceId);
}

@riverpod
Map<String, String> headers(
  Ref ref, {
  required String source,
  required String lang,
  required int? sourceId,
  String androidProxyServer = "",
}) {
  // Kept a while after the last listener, to cover a quick switch of tabs.
  final link = ref.keepAlive();
  Timer? timer;
  ref.onCancel(() {
    timer = Timer(const Duration(minutes: 5), link.close);
  });
  ref.onResume(() => timer?.cancel());
  ref.onDispose(() => timer?.cancel());
  final mSource = getSource(lang, source, sourceId, installedOnly: true);

  if (mSource == null) return {};
  final forgotten = _forgotten.stream
      .where((id) => id == null || id == mSource.id)
      .listen((_) => ref.invalidateSelf());
  ref.onDispose(forgotten.cancel);

  final cacheKey =
      '${mSource.id}|${mSource.version}|${mSource.sourceCode?.hashCode}|$androidProxyServer';
  final runsCode = switch (mSource.sourceCodeLanguage) {
    SourceCodeLanguage.dart ||
    SourceCodeLanguage.javascript ||
    SourceCodeLanguage.lnreader => true,
    _ => false,
  };
  Map<String, String> ask() => _sourceHeadersCache[cacheKey] ??= () {
    final said = _askSource(mSource, androidProxyServer);
    if (runsCode) _keepHeaders(mSource, said);
    return said;
  }();
  var base = _sourceHeadersCache[cacheKey];
  if (base == null) {
    final stored = _storedHeaders(mSource);
    if (stored == null ||
        !runsCode ||
        _sourceHeadersCache.containsKey(cacheKey)) {
      base = ask();
    } else {
      // A cover is drawn with what the source said last; its code is run
      // after the frame, not inside this build.
      base = stored;
      final later = Timer(Duration.zero, () {
        if (!mapEquals(ask(), stored)) ref.invalidateSelf();
      });
      ref.onDispose(later.cancel);
    }
  }
  if (mSource.sourceCodeLanguage != SourceCodeLanguage.mihon) return base;

  final headers = Map<String, String>.of(base);
  headers['user-agent'] = ref.watch(userAgentStateProvider);
  return headers;
}

/// Stores what [source] says now, for the next start to draw its first covers
/// with: an image that failed is not asked for again when its headers change.
void _keepHeaders(Source source, Map<String, String> said) {
  final id = source.id;
  if (id == null || said.isEmpty || mapEquals(said, _storedHeaders(source))) {
    return;
  }
  unawaited(
    sourceRepository
        .saveHeaders(id, jsonEncode(said))
        .catchError(
          (Object e, StackTrace st) =>
              recordError(e, stack: st, source: 'headers'),
        ),
  );
}

/// What [source] says of its headers now.
Map<String, String> _askSource(Source source, String androidProxyServer) {
  var headers = <String, String>{};
  // A source whose code won't run still loads its covers.
  try {
    final service = getExtensionService(source, androidProxyServer);
    try {
      headers = service.getHeaders();
    } finally {
      service.dispose();
    }
  } catch (e, stack) {
    SourceCodeErrors.report(source, 'Headers', e, stack);
  }
  // The stored ones are what the code said when it was installed: they stand
  // in only while it says nothing, or an old header would never go away.
  return headers.isEmpty ? _storedHeaders(source) ?? headers : headers;
}

/// Null for a source that has none stored.
Map<String, String>? _storedHeaders(Source source) {
  final stored = source.headers;
  if (stored == null || stored.isEmpty) return null;
  try {
    return (jsonDecode(stored) as Map).toMapStringString!;
  } catch (e, stack) {
    SourceCodeErrors.report(source, 'Headers', e, stack);
    return null;
  }
}
