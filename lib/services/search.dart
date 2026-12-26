import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/services/source_workers.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'search.g.dart';

@riverpod
Future<MPages?> search(
  Ref ref, {
  required Source source,
  required String query,
  required int page,
  required List<dynamic> filterList,
}) async {
  final proxyServer = ref.read(androidProxyServerStateProvider);
  return explainingSourceFailures(
    () => sourceWorkers.search(
      source: source,
      query: query,
      page: page,
      filters: filterList,
      proxyServer: proxyServer,
    ),
    nothing: (pages) => pages?.list.isEmpty ?? true,
    // Its plugins read an error page as a list with nothing on it; past the
    // first page that is how a list ends.
    errorFails:
        page == 1 && source.sourceCodeLanguage == SourceCodeLanguage.lnreader,
  );
}
