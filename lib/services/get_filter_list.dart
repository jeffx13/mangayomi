import 'dart:convert';

import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/eval/mihon/install_metadata.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/source_code_errors.dart';

/// None when the source's code will not run, so its screens open and say why.
List<dynamic> getFilterList({required Source source}) {
  try {
    // A Mihon source's are stored; a service kept from before has old ones.
    final filters = source.sourceCodeLanguage == SourceCodeLanguage.mihon
        ? source.getFilterList()?.filters ?? []
        : getCachedExtensionService(source, "").getFilterList().filters;
    SourceCodeErrors.clear(source.id);
    return filters;
  } catch (e, stack) {
    SourceCodeErrors.report(source, 'Filters', e, stack);
    return [];
  }
}

/// Asks a Mihon source's server for its filters again and keeps them: a source
/// may fetch its genres only once it has been used. False when nothing changed.
Future<bool> refreshFilterList(Source source, String androidProxyServer) async {
  if (source.sourceCodeLanguage != SourceCodeLanguage.mihon) return false;
  try {
    final filters = await fetchFilterListDalvik(
      MClient.init(reqcopyWith: {'useDartHttpClient': true}),
      source,
      androidProxyServer,
    );
    final said = jsonEncode(filters.toJson());
    if (filters.filters.isEmpty || said == source.filterList) return false;
    source.filterList = said;
    await sourceRepository.saveFilterList(source.id!, said);
    return true;
  } catch (_) {
    // Already recorded; the stored ones stay.
    return false;
  }
}
