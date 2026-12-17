import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/modules/anime/mixins/anime_skip_mixin.dart';
import 'package:mangayomi/modules/anime/utils/series_picks.dart';
import 'package:mangayomi/modules/anime/widgets/settings/number_wheel.dart';
import 'package:mangayomi/modules/anime/widgets/settings/settings_rows.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/show_search.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/extensions/duration.dart';
import 'package:shiori/shiori.dart';

String _time(int seconds) => Duration(seconds: seconds).label();

/// The player settings' Openings and endings: whether they are skipped by
/// themselves, what AniSkip has for the episode, and the times the show has
/// of its own.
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
  });

  /// The series' picks, which keep its own times.
  final SeriesPicks picks;

  /// The series' title, which a search for its show starts with.
  final String title;
  final ValueListenable<SkipReport> report;
  final ValueListenable<Duration> position;
  final ValueListenable<Duration?> total;
  final ValueChanged<DiscoveryMedia> onShow;

  /// Asks for the length of the opening, which is also the skip button's.
  final VoidCallback onPickOpeningLength;

  static String _partName(AppLocalizations l10n, SkipPart part) =>
      switch (part) {
        SkipPart.opening => l10n.skip_part_opening,
        SkipPart.ending => l10n.skip_part_ending,
        SkipPart.recap => l10n.skip_part_recap,
      };

  static String _answer(AppLocalizations l10n, SkipReport report) =>
      switch (report.state) {
        SkipLookup.off => l10n.aniskip_about,
        SkipLookup.searching => l10n.aniskip_searching,
        SkipLookup.noShow => l10n.aniskip_no_show,
        SkipLookup.failed => l10n.aniskip_failed,
        SkipLookup.done when report.found.isEmpty => l10n.aniskip_no_times,
        SkipLookup.done => [
          for (final s in report.found)
            '${_partName(l10n, s.part)} ${s.start.label()} – ${s.end.label()}',
        ].join(' · '),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final automatic = ref.watch(enableAutoSkipStateProvider);
    final aniSkip = ref.watch(enableAniSkipStateProvider);
    final defaultLength = ref.watch(defaultSkipIntroLengthStateProvider);
    const chevron = Icon(Symbols.chevron_right_rounded);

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
            ShioriSwitchRow(
              title: l10n.aniskip,
              subtitle: _answer(l10n, report.value),
              value: aniSkip,
              onChanged: ref.read(enableAniSkipStateProvider.notifier).set,
            ),
            if (aniSkip)
              ShioriSettingRow(
                title: l10n.aniskip_show,
                subtitle: report.value.show ?? l10n.search,
                trailing: chevron,
                onTap: () async {
                  final show = await showShioriSheet<DiscoveryMedia>(
                    context,
                    title: l10n.aniskip_show,
                    scrollable: false,
                    builder: (_) => _ShowSearch(title),
                  );
                  if (show != null) onShow(show);
                },
              ),
            SettingsSectionLabel(l10n.own_skip_times),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
              child: Text(
                l10n.own_skip_times_info,
                style: context.shiori.caption,
              ),
            ),
            ShioriSwitchRow(
              title: l10n.skip_part_opening,
              value: picks.skipOpening,
              onChanged: (v) => picks.skipOpening = v,
            ),
            if (picks.skipOpening) ...[
              ShioriSettingRow(
                title: l10n.skip_starts_at,
                subtitle: _time(picks.openingStart),
                trailing: chevron,
                onTap: () async {
                  final start = await pickOnWheel(
                    context,
                    title: l10n.skip_starts_at,
                    label: _time,
                    value: picks.openingStart,
                    from: 0,
                    to: 1800,
                  );
                  if (start != null) picks.openingStart = start;
                },
              ),
              ShioriSettingRow(
                title: l10n.skip_intro_length,
                subtitle: _time(picks.introLength ?? defaultLength),
                trailing: chevron,
                onTap: onPickOpeningLength,
              ),
              _StartsHere(
                position: position,
                onTap: (at) => picks.openingStart = at.inSeconds,
              ),
            ],
            ShioriSwitchRow(
              title: l10n.skip_part_ending,
              value: picks.skipEnding,
              onChanged: (v) => picks.skipEnding = v,
            ),
            if (picks.skipEnding) ...[
              ShioriSettingRow(
                title: l10n.skip_intro_length,
                subtitle: _time(picks.endingLength),
                trailing: chevron,
                onTap: () async {
                  final length = await pickOnWheel(
                    context,
                    title: l10n.skip_intro_length,
                    label: _time,
                    value: picks.endingLength,
                    from: 0,
                    to: 1800,
                  );
                  if (length != null) picks.endingLength = length;
                },
              ),
              _StartsHere(
                position: position,
                onTap: (at) {
                  final left = (total.value ?? Duration.zero) - at;
                  if (left > Duration.zero) picks.endingLength = left.inSeconds;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Sets a start to where the video is, which it shows as the video plays.
class _StartsHere extends StatelessWidget {
  const _StartsHere({required this.position, required this.onTap});

  final ValueListenable<Duration> position;
  final ValueChanged<Duration> onTap;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Duration>(
    valueListenable: position,
    builder: (context, at, _) => ShioriSettingRow(
      title: context.l10n.skip_starts_here(at.label()),
      icon: Symbols.flag_rounded,
      onTap: () => onTap(at),
    ),
  );
}

/// Searches for the show to ask AniSkip about.
class _ShowSearch extends StatefulWidget {
  const _ShowSearch(this.title);

  final String title;

  @override
  State<_ShowSearch> createState() => _ShowSearchState();
}

class _ShowSearchState extends State<_ShowSearch> {
  late final _query = TextEditingController(text: widget.title);
  late Future<List<DiscoveryMedia>> _shows = searchShows(widget.title);

  void _search() {
    final query = _query.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _shows = searchShows(query);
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
            child: TextField(
              controller: _query,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Symbols.search_rounded),
              ),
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
                      ? ErrorState(
                          detail: '${snapshot.error}',
                          onRetry: _search,
                        )
                      : ShioriEmptyState(
                          icon: Symbols.search_off_rounded,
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

  Widget _show(BuildContext context, DiscoveryMedia show) => ShioriListRow(
    title: show.title,
    titleMaxLines: 2,
    subtitle: [
      if (show.native != show.title) ?show.native,
      if (show.seasonYear != null) '${show.seasonYear}',
    ].join(' · '),
    leading: ShioriThumbnail(
      height: context.shiori.scaled(64),
      child: show.coverImage == null
          ? Icon(Symbols.movie_rounded, color: context.shiori.color.fgMuted)
          : Image(
              image: CustomExtendedNetworkImageProvider(show.coverImage!),
              fit: BoxFit.cover,
            ),
    ),
    onTap: () => Navigator.pop(context, show),
  );
}
