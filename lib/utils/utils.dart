import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';

Source? getSource(
  String lang,
  String name,
  int? sourceId, {
  bool installedOnly = false,
}) {
  try {
    return sourceRepository.findWithCode(
      lang,
      name,
      sourceId,
      installedOnly: installedOnly,
    );
  } catch (_) {
    return null;
  }
}
