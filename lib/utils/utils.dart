import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';

Source? getSource(
  String lang,
  String name,
  int? sourceId, {
  bool installedOnly = false,
}) {
  try {
    final sourcesList = sourceRepository.getAllOrInstalled(
      installedOnly: installedOnly,
    );
    bool byNameAndLang(Source element) =>
        element.name!.toLowerCase() == name.toLowerCase() &&
        element.lang == lang &&
        element.sourceCode != null;
    return sourcesList.firstWhere(
      (element) => sourceId != null
          ? element.id == sourceId && element.sourceCode != null
          : byNameAndLang(element),
      orElse: () {
        if (sourceId == null) throw ("Error when getting source");
        // A reinstall from another repository changes the id, so fall back to
        // name and language.
        return sourcesList.firstWhere(byNameAndLang);
      },
    );
  } catch (_) {
    return null;
  }
}
