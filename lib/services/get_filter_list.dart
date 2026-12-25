import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/source_code_errors.dart';

/// None when the source's code will not run, so its screens open and say why.
List<dynamic> getFilterList({required Source source}) {
  try {
    final filters = getCachedExtensionService(
      source,
      "",
    ).getFilterList().filters;
    SourceCodeErrors.clear(source.id);
    return filters;
  } catch (e, stack) {
    SourceCodeErrors.report(source, 'Filters', e, stack);
    return [];
  }
}
