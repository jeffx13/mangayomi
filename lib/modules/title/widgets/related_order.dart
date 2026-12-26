import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/widgets/related_format.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/discovery/fetch_watch_order.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/library_titles.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

typedef _Progress = ({int read, bool all});

/// On the one the page was opened from, a tap goes back.
class WatchOrderRow extends StatelessWidget {
  const WatchOrderRow({
    super.key,
    required this.item,
    required this.fromType,
    required this.fromId,
    required this.fromKey,
    required this.library,
    required this.first,
    required this.onOpen,
  });

  final WatchOrderItem item;

  /// The title the page was opened from, and where to find its row.
  final ItemType fromType;
  final int fromId;
  final Key fromKey;
  final LibraryTitles library;

  /// The row a television starts on, where the order has no row of the title.
  final bool first;

  final void Function(
    int? held, {
    required ItemType type,
    required String query,
    required TitleNames names,
  })
  onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = item.role == WatchOrderRole.current && item.depth == 0;
    final target = item.searchTarget;
    final type = target?.itemType ?? fromType;
    // A season or an episode opens its show, but carries no mark of its own.
    final held = current
        ? fromId
        : library.find(
            type,
            ids: item.ids,
            names: [
              if (item.depth == 0) ...[
                item.nameEnglish,
                item.name,
                item.nameNative,
              ],
              target?.query,
            ],
          );
    final progress = held == null || item.depth > 0
        ? null
        : _progress(held, item.episodeCount);
    final Widget? trailing;
    if (current) {
      trailing = Text(
        l10n.related_you_are_here,
        style: context.shiori.text.meta.copyWith(
          color: context.shiori.color.fgMuted,
          fontWeight: FontWeight.w700,
        ),
      );
    } else if (progress?.all ?? false) {
      trailing = Icon(
        Symbols.check_rounded,
        color: context.shiori.color.fgMuted,
      );
    } else if (held == null && item.depth == 0) {
      trailing = Icon(
        Symbols.add_rounded,
        color: context.shiori.color.fgMuted,
        semanticLabel: l10n.add_to_library,
      );
    } else {
      trailing = null;
    }
    final name = item.name.isEmpty && item.seasonNumber != null
        ? l10n.watch_order_season(item.seasonNumber!)
        : (item.nameEnglish ?? '').isNotEmpty
        ? item.nameEnglish!
        : item.name;
    return InkWell(
      key: current ? fromKey : null,
      autofocus: isTv && (current || first),
      onTap: current
          ? () => context.pop()
          : target == null
          ? null
          : () => onOpen(
              held,
              type: type,
              query: target.query,
              names: TitleNames(
                english: item.nameEnglish,
                native: item.nameNative,
              ),
            ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: item.depth.clamp(0, 2) * ShioriSpace.s24,
        ),
        child: ShioriListRow(
          leading: ShioriThumbnail(
            child: Image(
              image: coverProvider(toImgUrl(item.image)),
              fit: BoxFit.cover,
            ),
          ),
          title: name,
          titleMaxLines: 2,
          subtitle: _about(context, l10n, type, progress),
          trailing: trailing,
        ),
      ),
    );
  }

  static _Progress? _progress(int mangaId, int? total) {
    final name = mangaRepository.findById(mangaId)?.name ?? '';
    final recognition = ChapterRecognition();
    final all = <Object>{};
    final read = <Object>{};
    for (final chapter in chapterRepository.getAllByMangaId(mangaId)) {
      if (chapter.isExtra ?? false) continue;
      // Two groups' releases of one chapter count once.
      final number = recognition.seasonAndNumberOf(name, chapter);
      final Object key = number.$2 == null ? chapter.id! : number;
      all.add(key);
      if (chapter.isRead ?? false) read.add(key);
    }
    if (read.isEmpty) return null;
    return (read: read.length, all: read.length >= (total ?? all.length));
  }

  String _about(
    BuildContext context,
    AppLocalizations l10n,
    ItemType type,
    _Progress? progress,
  ) {
    final video = type == ItemType.anime;
    final format = item.format;
    return [
      if (format != null &&
          !const {'', 'TV', 'MANGA', 'NOVEL'}.contains(format))
        formatInWords(l10n, format),
      if (item.seasonNumber case final season? when item.name.isNotEmpty)
        l10n.watch_order_season(season),
      if (item.episodeNumber case final episode?)
        l10n.watch_order_episode(episode),
      if (item.episodeCount case final count? when count > 1)
        countOfChapters(l10n, type, count),
      if (progress == null)
        ?_date(context)
      else if (progress.all)
        video ? l10n.related_seen : l10n.related_read
      else
        video
            ? l10n.related_n_seen(progress.read)
            : l10n.related_n_read(progress.read),
    ].join(' · ');
  }

  String? _date(BuildContext context) {
    final year = item.year;
    final month = item.month;
    if (year == null) return null;
    return month == null
        ? '$year'
        : DateFormat.yMMMM(Localizations.localeOf(context).toLanguageTag())
              .format(DateTime(year, month));
  }
}

class WatchOrderSourceSelector extends StatelessWidget {
  const WatchOrderSourceSelector({
    super.key,
    required this.plan,
    required this.title,
    required this.onChosen,
  });

  final WatchOrderPlan plan;

  final String title;
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final source = plan.source;
    final name = source.name ?? source.service;
    final label = switch (source.kind) {
      WatchOrderSourceKind.animeReleaseOrder => source.service,
      WatchOrderSourceKind.traktOfficialList =>
        l10n.watch_order_source_official_collection(name),
      WatchOrderSourceKind.traktCommunityList when source.author != null =>
        l10n.watch_order_source_community_list(name, source.author!),
      WatchOrderSourceKind.traktCommunityList =>
        l10n.watch_order_source_trakt_collection(name),
      WatchOrderSourceKind.traktSeasons => l10n.watch_order_source_seasons(
        title,
      ),
    };
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ShioriSpace.s16,
        0,
        ShioriSpace.s16,
        ShioriSpace.s8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ShioriSpace.s8,
        children: [
          Text(label, style: context.shiori.caption),
          if (plan.options.length > 1)
            DropdownButtonFormField<String>(
              initialValue: plan.selectedOptionKey,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.watch_order_select_source,
                isDense: true,
              ),
              items: [
                for (final option in plan.options)
                  DropdownMenuItem(
                    value: option.key,
                    child: Text(
                      _optionLabel(l10n, option),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (key) {
                if (key == null || key == plan.selectedOptionKey) return;
                onChosen(key);
              },
            ),
        ],
      ),
    );
  }

  String _optionLabel(AppLocalizations l10n, WatchOrderOption option) {
    if (option.isOfficial) {
      return l10n.watch_order_source_official_collection(option.name);
    }
    final author = option.author;
    return author == null
        ? l10n.watch_order_source_trakt_collection(option.name)
        : l10n.watch_order_source_community_list(option.name, author);
  }
}
