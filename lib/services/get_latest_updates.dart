import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/services/source_workers.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'get_latest_updates.g.dart';

@riverpod
Future<MPages?> getLatestUpdates(
  Ref ref, {
  required Source source,
  required int page,
}) async {
  final proxyServer = ref.read(androidProxyServerStateProvider);
  return explainingSourceFailures(
    () => sourceWorkers.getLatestUpdates(
      source: source,
      page: page,
      proxyServer: proxyServer,
    ),
    nothing: (pages) => pages?.list.isEmpty ?? true,
    // Its plugins read an error page as a list with nothing on it; past the
    // first page that is how a list ends.
    errorFails:
        page == 1 && source.sourceCodeLanguage == SourceCodeLanguage.lnreader,
  );
}
