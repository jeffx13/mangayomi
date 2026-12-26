import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/download_manager/next_downloads.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';
import 'package:mangayomi/services/reader/next_chapter.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';

/// Without [count], all of [titles], or with [unreadOnly] all unread ones;
/// [undo] as [queueDownloads] takes it.
/// Titles whose chapters were never loaded come back as [unloaded].
Future<({List<Chapter> queued, List<Manga> unloaded})> queueNextDownloads(
  ProviderContainer container,
  List<Manga> titles, {
  required int? count,
  bool unreadOnly = false,
  bool undo = false,
}) async {
  final incognito = container.read(incognitoModeStateProvider);
  final downloads = downloadRepository.getAll();
  final wanted = <Chapter>[];
  final unloaded = <Manga>[];
  var looked = false;
  var unread = false;
  for (final manga in titles) {
    if (manga.isLocalArchive ?? false) continue;
    manga.chapters.loadSync();
    if (manga.chapters.isEmpty) {
      unloaded.add(manga);
      continue;
    }
    looked = true;
    if (count == null) {
      final listed = manga.getChapterListForReading(
        followSkipSettings: false,
        toDownload: true,
      );
      unread = unread || listed.any((c) => c.isRead != true);
      wanted.addAll(listed.where((c) => !unreadOnly || c.isRead != true));
      continue;
    }
    var opening = openingChapterFor(manga, incognito: incognito);
    // One the list's filters hide is not counted from.
    if (!manga
        .getFilteredChapters(toDownload: true)
        .any((c) => c.id == opening?.id)) {
      opening = null;
    }
    final listed = manga.getChapterListForReading(
      current: opening,
      followSkipSettings: false,
      toDownload: true,
    );
    unread = unread || listed.any((c) => c.isRead != true);
    wanted.addAll(
      selectNextDownloadsFrom(
        listed,
        opening,
        count: count,
        downloads: downloads,
      ),
    );
  }
  final note = unloaded.isEmpty
      ? null
      : (AppLocalizations l10n) => l10n.downloads_not_loaded(
          summarizeNames([for (final manga in unloaded) manga.name ?? '']),
        );
  var queued = const <Chapter>[];
  if (looked && !unread && (unreadOnly || count != null)) {
    // All is read, which "already downloaded or queued" would not say.
    final anime = titles.first.itemType == ItemType.anime;
    botToast(
      localizedMessage(
        (l10n) => [
          anime ? l10n.no_unwatched_to_download : l10n.no_unread_to_download,
          ?note?.call(l10n),
        ].join('\n'),
      ),
    );
  } else if (looked) {
    queued = await queueDownloads(container, wanted, note: note, undo: undo);
  } else if (titles.isNotEmpty) {
    // Nothing to queue: none was loaded, or all are files of one's own.
    botToast(
      localizedMessage(note ?? (l10n) => l10n.already_downloaded_or_queued),
    );
  }
  return (queued: queued, unloaded: unloaded);
}
