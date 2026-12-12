import 'dart:convert';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/haptics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';
import 'package:mangayomi/modules/manga/detail/widgets/read_action.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/modules/manga/widgets/manga_image_card_widget.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

import 'package:mangayomi/modules/widgets/entry_badge_chip.dart';

export 'package:mangayomi/modules/widgets/entry_badge_chip.dart';

/// Resolves the correct [ImageProvider] for a manga entry, preferring a custom
/// local cover over the remote URL. Remote covers are wrapped in
/// [coverProvider] so they decode at thumbnail resolution rather than the
/// source resolution — see refs #609.
ImageProvider resolveCoverImage(Manga entry, WidgetRef ref) {
  if (entry.customCoverImage != null) return _customCover(entry);
  // An orphaned/corrupted entry can have a null source or lang (e.g. its
  // source was uninstalled, or a legacy record). Skip source headers in that
  // case instead of force-unwrapping — otherwise the whole tile throws while
  // building and the entry becomes an un-removable "gray square". See #708.
  final canUseSourceHeaders =
      !(entry.isLocalArchive ?? false) &&
      entry.source != null &&
      entry.lang != null;
  return coverProvider(
    toImgUrl(entry.customCoverFromTracker ?? entry.imageUrl ?? ''),
    headers: canUseSourceHeaders
        ? ref.watch(
            headersProvider(
              source: entry.source!,
              lang: entry.lang!,
              sourceId: entry.sourceId,
            ),
          )
        : null,
  );
}

/// Custom covers by title, decoded once at thumbnail size: each read of a
/// title brings a new list of the same bytes, whose new key decoded the
/// full picture again on every rebuild.
// ponytail: keyed by length, so a new cover of the very same length shows
// after a restart; hash the bytes if that is ever seen
final _customCovers = <int, (int, ImageProvider)>{};

ImageProvider _customCover(Manga entry) {
  final bytes = entry.customCoverImage!;
  final id = entry.id ?? -1;
  final cached = _customCovers[id];
  if (cached != null && cached.$1 == bytes.length) return cached.$2;
  final provider = ResizeImage(
    MemoryImage(bytes as Uint8List),
    width: coverDecodeWidth,
    policy: ResizeImagePolicy.fit,
  );
  _customCovers[id] = (bytes.length, provider);
  return provider;
}

/// Handles a long-press or secondary tap on a library entry.
///
/// Toggles long-press selection mode on the first activation, then simply
/// toggles the individual entry on subsequent taps.
void handleLongOrSecondaryTap(bool isLongPressed, WidgetRef ref, Manga entry) {
  ref.read(mangasListStateProvider.notifier).update(entry);
  if (!isLongPressed) {
    selectionHaptic();
    ref.read(isLongPressedStateProvider.notifier).update(!isLongPressed);
  }
}

/// Handles a primary tap on a library entry.
///
/// In selection mode ([isLongPressed]) it toggles the entry. Otherwise it
/// navigates to the reader and refreshes the library providers on return.
Future<void> onTapEntry({
  required bool isLongPressed,
  required WidgetRef ref,
  required BuildContext context,
  required Manga entry,
}) async {
  if (isLongPressed) {
    ref.read(mangasListStateProvider.notifier).update(entry);
    return;
  }

  final isLocalArchive = entry.isLocalArchive ?? false;
  // A book of one's own opens where it was left, as a reader's shelf does;
  // its details are a tap away in the reader.
  if (isLocalArchive && entry.itemType == ItemType.novel) {
    final chapter =
        resumeTargetFor(
          entry,
          incognito: ref.read(incognitoModeStateProvider),
        ) ??
        entry.getChapterListForReading().firstOrNull;
    if (chapter != null) {
      chapter.manga.value ??= entry;
      await pushMangaReaderView(context: context, chapter: chapter);
      return;
    }
  }
  await pushToMangaReaderDetail(
    ref: ref,
    archiveId: isLocalArchive ? entry.id : null,
    context: context,
    lang: entry.lang ?? '',
    mangaM: entry,
    source: entry.source ?? '',
    sourceId: entry.sourceId,
  );
}

/// The badges at the top of a library cover: Local, the number of
/// downloaded chapters, and the number of unread ones, each in its own
/// status colour. Renders nothing when there is nothing to count, so a cover
/// never carries an empty "0".
class LibraryBadgeWidget extends ConsumerWidget {
  final Manga entry;
  final bool showLocal;
  final bool showDownloaded;
  final Settings settings;

  const LibraryBadgeWidget({
    super.key,
    required this.entry,
    required this.showLocal,
    required this.showDownloaded,
    required this.settings,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLocalArchive = entry.isLocalArchive ?? false;
    final hasLocal = showLocal && isLocalArchive;

    int downloadCount = 0;
    if (showDownloaded) {
      final downloadedIds =
          ref.watch(downloadedChapterIdsProvider).asData?.value ??
          const <int>{};
      for (final c in entry.chapters) {
        if (c.id != null && downloadedIds.contains(c.id)) {
          downloadCount++;
        }
      }
    }

    // A book says how far it is read; its sections are not chapters to count.
    final percentRead = isLocalArchive && entry.itemType == ItemType.novel
        ? bookPercentRead(entry.chapters)
        : null;
    // Scanlator-aware: the badge count respects the per-manga scanlator filter.
    final unreadCount = percentRead != null
        ? 0
        : entry.unreadChaptersCount(settings);
    final reading = percentRead != null && percentRead > 0 && percentRead < 100;

    if (!hasLocal && downloadCount == 0 && unreadCount == 0 && !reading) {
      return const SizedBox.shrink();
    }

    final c = context.shiori.color;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        if (hasLocal) EntryBadgeChip(label: context.l10n.local),
        if (downloadCount > 0)
          EntryBadgeChip(label: downloadCount.toString(), tone: c.downloaded),
        if (unreadCount > 0)
          EntryBadgeChip(label: unreadCount.toString(), tone: c.unread),
        if (reading) EntryBadgeChip(label: '$percentRead%', tone: c.unread),
      ],
    );
  }
}

/// How much of a book is read, 0 to 100: all of it once every chapter is
/// read, else the share of the whole book before the place last saved by the
/// book reader; for a book read only before that, the chapters read and the
/// part of each one begun. Null with no sections.
int? bookPercentRead(Iterable<Chapter> sections) {
  if (sections.isEmpty) return null;
  if (sections.every((s) => s.isRead ?? false)) return 100;
  final latest = sections
      .where((s) => (s.position ?? '').isNotEmpty)
      .sortedBy<num>((s) => s.updatedAt ?? 0)
      .lastOrNull;
  if (latest != null) {
    try {
      if (jsonDecode(latest.position!) case {'f': final num f}) {
        return (f.clamp(0, 1) * 100).floor();
      }
    } on FormatException {
      // not one the reader wrote
    }
  }
  // ponytail: each section counts the same, whatever its length
  var read = 0.0;
  for (final section in sections) {
    final at = section.lastPageRead;
    read += (section.isRead ?? false)
        ? 1
        // "1" is an unread mark's start over, not a section read through
        : at == '1'
        ? 0
        : (double.tryParse(at ?? '') ?? 0).clamp(0.0, 1.0);
  }
  return (read / sections.length * 100).floor();
}
