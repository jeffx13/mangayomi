import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mangayomi/eval/interface.dart';
import 'package:mangayomi/models/source.dart';

import 'dart/service.dart';
import 'javascript/service.dart';
import 'mihon/service.dart';
import 'lnreader/service.dart';
import 'aidoku/service.dart';

ExtensionService getExtensionService(Source source, String androidProxyServer) {
  return switch (source.sourceCodeLanguage) {
    SourceCodeLanguage.dart => DartExtensionService(source),
    SourceCodeLanguage.javascript => JsExtensionService(source),
    SourceCodeLanguage.mihon => MihonExtensionService(
      source,
      androidProxyServer,
    ),
    SourceCodeLanguage.lnreader => LNReaderExtensionService(source),
    SourceCodeLanguage.aidoku => AidokuExtensionService(source),
  };
}

/// Creating an extension service evaluates the entire extension source, which
/// is far too slow for UI-thread paths (headers, filters, preferences, ...).
/// This keeps a small pool of live services keyed by source version so those
/// paths pay the spin-up cost once. Returned instances are shared — callers
/// must NOT dispose them; evicted instances are disposed here.
const _cachedServiceLimit = 6;
final _serviceCache = <String, ExtensionService>{};

/// Builds the services; a test hands in its own.
@visibleForTesting
ExtensionService Function(Source source, String androidProxyServer)
createExtensionService = getExtensionService;

/// Calls still running on a cached service, which eviction must not cut off.
final _callsRunning = <ExtensionService, int>{};
final _evictedWhileRunning = <ExtensionService>{};

ExtensionService getCachedExtensionService(
  Source source,
  String androidProxyServer,
) {
  // Only Mihon uses the proxy; keying the rest by it built a second runtime
  // for the same source whenever callers passed different values.
  final proxy = source.sourceCodeLanguage == SourceCodeLanguage.mihon
      ? androidProxyServer
      : '';
  final key =
      '${source.id}|${source.version}|${source.sourceCode?.hashCode}|$proxy';
  final cached = _serviceCache.remove(key);
  if (cached != null) {
    _serviceCache[key] = cached; // re-insert as most recently used
    return cached;
  }
  final service = createExtensionService(source, androidProxyServer);
  _serviceCache[key] = service;
  if (_serviceCache.length > _cachedServiceLimit) {
    final evicted = _serviceCache.remove(_serviceCache.keys.first)!;
    if (_callsRunning.containsKey(evicted)) {
      _evictedWhileRunning.add(evicted);
    } else {
      evicted.dispose();
    }
  }
  return service;
}

Future<T> withExtensionService<T>(
  Source source,
  String proxyServer,
  Future<T> Function(ExtensionService service) action,
) async {
  // An Aidoku service unzips the package and compiles its WASM, which a call
  // must not pay for every time; the cache disposes it when it is evicted.
  final shared = source.sourceCodeLanguage == SourceCodeLanguage.aidoku;
  final service = shared
      ? getCachedExtensionService(source, proxyServer)
      : createExtensionService(source, proxyServer);
  if (shared) _callsRunning.update(service, (n) => n + 1, ifAbsent: () => 1);
  try {
    return await action(service);
  } finally {
    if (!shared) {
      service.dispose();
    } else if (_callsRunning.update(service, (n) => n - 1) == 0) {
      _callsRunning.remove(service);
      if (_evictedWhileRunning.remove(service)) service.dispose();
    }
  }
}
