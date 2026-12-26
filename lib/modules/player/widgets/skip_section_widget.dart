import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/modules/player/find_subtitles/subtitle_providers.dart';
import 'package:mangayomi/modules/player/mixins/anime_skip_mixin.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/widgets/settings/number_wheel.dart';
import 'package:mangayomi/modules/player/widgets/settings/settings_rows.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/discovery/show_search.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/services/subtitles/cinemeta.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:shiori/shiori.dart';

String _time(int seconds) => clockTime(Duration(seconds: seconds));

/// Openings and endings: skipping by itself, viewers' times and the show's.
class SkipSectionWidget extends ConsumerWidget {
  const SkipSectionWidget({
    super.key,
    required this.picks,
    required this.title,
    required this.report,
    required this.position,
    required this.total,
    required this.onShow,
    required this.onPickOpeningLength,
    this.episode,
    this.onOpeningLength,
    this.sound = false,
  });

  /// The file playing, which what is marked belongs to.
  final int? episode;

  /// Told the opening's length once marks have set it.
  final ValueChanged<int>? onOpeningLength;

  /// A file of sound has its own times only: viewers mark shows.
  final bool sound;

  /// The series' picks, which keep its own times.
  final SeriesPicks picks;

  /// The series' title, which a search for its show starts with.
  final String title;
  final ValueListenable<SkipReport> report;
  final ValueListenable<Duration> position;
  final ValueListenable<Duration?> total;
  final ValueChanged<SkipChoice> onShow;

  /// Asks for the skip button's length, which is also the opening's.
  final VoidCallback onPickOpeningLength;

  static String _partName(AppLocalizations l10n, SkipPart part) =>
      switch (part) {
        SkipPart.opening => l10n.skip_part_opening,
        SkipPart.ending => l10n.skip_part_ending,
        SkipPart.recap => l10n.skip_part_recap,
      };

  static String _answer(
    AppLocalizations l10n,
    SkipReport report,
  ) => switch (report.state) {
    SkipLookup.off => l10n.aniskip_about,
    SkipLookup.searching => l10n.aniskip_searching,
    SkipLookup.noShow => l10n.aniskip_no_show,
    SkipLookup.failed => l10n.aniskip_failed,
    SkipLookup.done when report.found.isEmpty => l10n.aniskip_no_times,
    SkipLookup.done => [
      for (final s in report.found)
        '${_partName(l10n, s.part)} ${clockTime(s.start)} – ${clockTime(s.end)}',
    ].join(' · '),
  };

  void _markOpening(
    AppLocalizations l10n,
    Duration at, {
    required bool isStart,
    required int length,
  }) {
    final marks = picks.openingMarks?.episode == episode
        ? picks.openingMarks
        : null;
    final start = Duration(seconds: picks.openingStart);
    final (from, to) = markedSpan(
      start: start,
      end: start + Duration(seconds: length),
      at: at,
      length: total.value ?? Duration.zero,
      isStart: isStart,
      markedStart: marks?.start,
      markedEnd: marks?.end,
    );
    picks.openingMarks = (
      episode: episode,
      start: isStart ? at : marks?.start,
      end: isStart ? marks?.end : at,
    );
    final takes = to.inSeconds - from.inSeconds;
    if (takes <= 0) return;
    picks
      ..openingStart = from.inSeconds
      ..introLength = takes
      ..skipOpening = true;
    onOpeningLength?.call(takes);
  }

  void _markEnding(
    AppLocalizations l10n,
    Duration at, {
    required bool isStart,
  }) {
    final length = total.value ?? Duration.zero;
    if (length <= Duration.zero || at >= length && isStart) return;
    final marks = picks.endingMarks?.episode == episode
        ? picks.endingMarks
        : null;
    final (from, to) = markedSpan(
      start: length - Duration(seconds: picks.endingLength),
      end: length - Duration(seconds: picks.endingTail),
      at: at,
      length: length,
      isStart: isStart,
      markedStart: marks?.start,
      markedEnd: marks?.end,
    );
    picks.endingMarks = (
      episode: episode,
      start: isStart ? at : marks?.start,
      end: isStart ? marks?.end : at,
    );
    final left = length - from;
    final tail = length - to;
    if (left.inSeconds <= tail.inSeconds) return;
    picks
      ..endingLength = left.inSeconds
      ..endingTail = tail.inSeconds
      ..skipEnding = true;
    // Why nothing gets skipped: see [episodeSkips].
    if ((left - tail) * 2 >= length) {
      botToast(
        sound ? l10n.skip_ending_too_long_file : l10n.skip_ending_too_long,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final automatic = ref.watch(enableAutoSkipStateProvider);
    final aniSkip = ref.watch(enableAniSkipStateProvider);
    final defaultLength = ref.watch(defaultSkipIntroLengthStateProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: ListenableBuilder(
        listenable: Listenable.merge([picks, report]),
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShioriSwitchRow(
              title: l10n.enable_auto_skip,
              subtitle: l10n.enable_auto_skip_info,
              value: automatic,
              onChanged: ref.read(enableAutoSkipStateProvider.notifier).set,
            ),
            if (!sound)
              ShioriSwitchRow(
                title: l10n.aniskip,
                subtitle: _answer(l10n, report.value),
                value: aniSkip,
                onChanged: ref.read(enableAniSkipStateProvider.notifier).set,
              ),
            if (aniSkip && !sound)
              ShioriSettingRow(
                title: l10n.aniskip_show,
                value: report.value.show ?? l10n.search,
                onTap: () async {
                  final show = await showShioriSheet<SkipChoice>(
                    context,
                    title: l10n.aniskip_show,
                    scrollable: false,
                    builder: (_) => _ShowSearch(
                      title,
                      film:
                          (total.value ?? Duration.zero) >
                          const Duration(minutes: 70),
                    ),
                  );
                  if (show != null) onShow(show);
                },
              ),
            if (!sound) ...[
              SettingsSectionLabel(l10n.own_skip_times),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s16,
                ),
                child: Text(
                  l10n.own_skip_times_info,
                  style: context.shiori.caption,
                ),
              ),
              ShioriSettingRow(
                title: l10n.skip_button_jumps,
                value: _time(picks.introLength ?? defaultLength),
                onTap: onPickOpeningLength,
              ),
            ],
            ShioriSwitchRow(
              title: l10n.skip_part_opening,
              value: picks.skipOpening,
              onChanged: (v) => picks.skipOpening = v,
            ),
            if (picks.skipOpening) ...[
              ShioriSettingRow(
                title: l10n.skip_starts_at,
                value: _time(picks.openingStart),
                onTap: () async {
                  final start = await pickTime(
                    context,
                    title: l10n.skip_starts_at,
                    value: picks.openingStart,
                    from: 0,
                    to: 1800,
                  );
                  if (start != null) picks.openingStart = start;
                },
              ),
              // A video has it above, as the Skip button's.
              if (sound)
                ShioriSettingRow(
                  title: l10n.skip_intro_length,
                  value: _time(picks.introLength ?? defaultLength),
                  onTap: onPickOpeningLength,
                ),
            ],
            _Marks(
              position: position,
              onMark: (at, isStart) => _markOpening(
                l10n,
                at,
                isStart: isStart,
                length: picks.introLength ?? defaultLength,
              ),
            ),
            ShioriSwitchRow(
              title: l10n.skip_part_ending,
              value: picks.skipEnding,
              onChanged: (v) => picks.skipEnding = v,
            ),
            if (picks.skipEnding) ...[
              ShioriSettingRow(
                title: l10n.skip_intro_length,
                value: _time(picks.endingLength),
                onTap: () async {
                  final length = await pickTime(
                    context,
                    title: l10n.skip_intro_length,
                    value: picks.endingLength,
                    from: 0,
                    to: 1800,
                  );
                  if (length != null) picks.endingLength = length;
                },
              ),
              if (picks.endingTail > 0)
                ShioriSettingRow(
                  title: l10n.skip_left_after,
                  value: _time(picks.endingTail),
                  onTap: () async {
                    final tail = await pickTime(
                      context,
                      title: l10n.skip_left_after,
                      value: picks.endingTail,
                      from: 0,
                      to: 1800,
                    );
                    if (tail != null) picks.endingTail = tail;
                  },
                ),
            ],
            _Marks(
              position: position,
              onMark: (at, isStart) => _markEnding(l10n, at, isStart: isStart),
            ),
          ],
        ),
      ),
    );
  }
}

/// Marks where the part starts and ends, at the time of the picture.
class _Marks extends StatelessWidget {
  const _Marks({required this.position, required this.onMark});

  final ValueListenable<Duration> position;
  final void Function(Duration at, bool isStart) onMark;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Duration>(
    valueListenable: position,
    builder: (context, at, _) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final (label, isStart) in [
                (context.l10n.skip_mark_start, true),
                (context.l10n.skip_mark_end, false),
              ]) ...[
                if (!isStart) const SizedBox(width: ShioriSpace.s8),
                Expanded(
                  child: ShioriButton.secondary(
                    label: label,
                    maxLines: 2,
                    onPressed: () => onMark(at, isStart),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: ShioriSpace.s4),
          Text(
            context.l10n.skip_mark_at(clockTime(at)),
            textAlign: TextAlign.center,
            style: context.shiori.caption,
          ),
        ],
      ),
    ),
  );
}

/// Searches for the show the title is: an anime, any other series or a film.
class _ShowSearch extends ConsumerStatefulWidget {
  const _ShowSearch(this.title, {required this.film});

  final String title;

  /// Whether the video is as long as a film, which are then listed first.
  final bool film;

  @override
  ConsumerState<_ShowSearch> createState() => _ShowSearchState();
}

class _ShowSearchState extends ConsumerState<_ShowSearch> {
  late final _query = TextEditingController(text: widget.title);
  late var _shows = _found(widget.title);

  /// Those of the sites that answer; an error where none does.
  Future<List<SkipChoice>> _found(String query) async {
    Object? trouble;
    Future<List<SkipChoice>> from<T>(
      Future<List<T>> found,
      SkipChoice Function(T show) choice,
    ) async {
      try {
        return [for (final show in await found) choice(show)];
      } catch (error) {
        trouble = error;
        return const [];
      }
    }

    final cinemeta = Cinemeta(ref.read(subtitleNetProvider));
    final [anime, series, films] = await Future.wait([
      from(searchShows(query), (show) => (anime: show, series: null)),
      for (final film in const [false, true])
        from(
          cinemeta.search(query, film: film),
          (show) => (anime: null, series: show),
        ),
    ]);
    final found = widget.film
        ? [...films, ...anime, ...series]
        : [...anime, ...series, ...films];
    if (found.isEmpty && trouble != null) throw trouble!;
    return found;
  }

  void _search() {
    final query = _query.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _shows = _found(query);
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.75),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
            child: ShioriSearchField(
              controller: _query,
              hint: l10n.search,
              onSubmitted: (_) => _search(),
            ),
          ),
          Flexible(
            child: FutureBuilder(
              future: _shows,
              builder: (context, snapshot) {
                final shows = snapshot.data;
                if (snapshot.connectionState == ConnectionState.done &&
                    shows != null &&
                    shows.isNotEmpty) {
                  return ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.only(
                      top: ShioriSpace.s8,
                      bottom: ShioriSpace.s16 + media.padding.bottom,
                    ),
                    itemCount: shows.length,
                    itemBuilder: (context, i) => _show(context, shows[i]),
                  );
                }
                return SizedBox(
                  height: context.shiori.scaled(240),
                  child: snapshot.connectionState != ConnectionState.done
                      ? const ShioriLoading()
                      : snapshot.hasError
                      ? ErrorState(detail: snapshot.error, onRetry: _search)
                      : ShioriEmptyState(
                          mood: ShioriMood.searching,
                          title: l10n.no_result,
                          compact: true,
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _show(BuildContext context, SkipChoice show) {
    final (:anime, :series) = show;
    final cover = anime?.coverImage ?? series?.poster;
    return ShioriListRow(
      title: anime?.title ?? series!.name,
      titleMaxLines: 2,
      subtitle: [
        if (anime != null) context.l10n.anime,
        if (anime?.native != anime?.title) ?anime?.native,
        if (anime?.seasonYear case final year?) '$year',
        if (series?.film ?? false) context.l10n.format_movie,
        ?series?.years,
      ].join(' · '),
      leading: ShioriThumbnail(
        height: context.shiori.scaled(64),
        child: cover == null
            ? Icon(Symbols.movie_rounded, color: context.shiori.color.fgMuted)
            : Image(
                image: CustomExtendedNetworkImageProvider(cover),
                fit: BoxFit.cover,
              ),
      ),
      onTap: () => Navigator.pop(context, show),
    );
  }
}
