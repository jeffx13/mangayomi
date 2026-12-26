import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';
import 'package:mangayomi/utils/localized_message.dart';

/// A local file that can't be opened; its text says why, in the app's
/// language.
class LocalFileUnavailable implements Exception {
  const LocalFileUnavailable(this.problem, this.folder);
  final LocalFileProblem problem;
  final String folder;

  @override
  String toString() =>
      localizedMessage((l) => localFileProblemMessage(l, problem, folder));
}

/// The headline of a page that says it, and what to do under it.
(String, String) localFileProblemWords(
  AppLocalizations l10n,
  LocalFileProblem problem,
  String folder,
) => problem == LocalFileProblem.folderNotSetUp
    ? (l10n.not_on_this_device, l10n.folder_not_set_up_advice(folder))
    : (l10n.cannot_open_title, localFileProblemMessage(l10n, problem, folder));

/// What to tell the reader about [problem] with a file in [folder].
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
