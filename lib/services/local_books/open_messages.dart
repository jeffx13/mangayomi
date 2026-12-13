import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';

/// What to tell the reader about [problem] with a book in [folder].
String localFileProblemMessage(
  AppLocalizations l10n,
  LocalFileProblem problem,
  String folder,
) => switch (problem) {
  LocalFileProblem.folderNotSetUp => l10n.book_folder_not_set_up(folder),
  LocalFileProblem.folderUnreachable => l10n.local_folder_unreachable(folder),
  LocalFileProblem.missing => l10n.book_file_missing(folder),
  LocalFileProblem.notDownloaded => l10n.file_not_downloaded,
  LocalFileProblem.stillDownloading => l10n.book_still_downloading,
};
