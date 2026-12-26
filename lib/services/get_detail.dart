import 'dart:async';

import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/source_workers.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'get_detail.g.dart';

@riverpod
Future<MManga> getDetail(
  Ref ref, {
  required String url,
  required Source source,
}) async {
  final proxyServer = ref.read(androidProxyServerStateProvider);

  // An LNReader plugin reads an error page as a title without chapters.
  final lnreader = source.sourceCodeLanguage == SourceCodeLanguage.lnreader;
  final manga = await explainingSourceFailures<MManga>(
    () => sourceWorkers.getDetail(
      source: source,
      url: url,
      proxyServer: proxyServer,
    ),
    nothing: lnreader ? (manga) => manga.chapters?.isEmpty ?? true : null,
    errorFails: lnreader,
  );
  // Told apart now: later it no longer shows how a date was told.
  final now = DateTime.now().millisecondsSinceEpoch;
  for (final chapter in manga.chapters ?? const <MChapter>[]) {
    chapter.dateUpload = markRough(chapter.dateUpload, now);
  }
  return manga;
}
