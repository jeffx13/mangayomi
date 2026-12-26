import 'dart:async';

import 'package:mangayomi/providers/danmaku_provider.dart';
import 'package:mangayomi/modules/player/mixins/anime_playback_failure_mixin.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/player/find_subtitles/find_subtitles_panel.dart';
import 'package:mangayomi/modules/player/lines/learning_panel.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/mixins/anime_mpv_bridge_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_skip_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_sleep_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/player/providers/auto_play_next_provider.dart';
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/player_labels.dart';
import 'package:mangayomi/modules/player/utils/player_shortcuts.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/utils/track_list_builder.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:mangayomi/modules/player/widgets/anime_screenshot_sheet.dart';
import 'package:mangayomi/modules/player/widgets/audio_section_widget.dart';
import 'package:mangayomi/modules/player/widgets/danmaku_find.dart';
import 'package:mangayomi/modules/player/widgets/danmaku_glyph.dart';
import 'package:mangayomi/modules/player/widgets/danmaku_layer.dart';
import 'package:mangayomi/modules/player/widgets/other_sources.dart';
import 'package:mangayomi/modules/player/widgets/picture_panel.dart';
import 'package:mangayomi/modules/player/widgets/player_settings_sections.dart';
import 'package:mangayomi/modules/player/widgets/skip_amount_setting.dart';
import 'package:mangayomi/modules/player/widgets/skip_section_widget.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_section_widget.dart';
import 'package:mangayomi/modules/player/utils/video_filters.dart';
import 'package:mangayomi/modules/player/widgets/video_filters_section.dart';
import 'package:mangayomi/modules/player/widgets/unified_settings_sheet.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/speed_text.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:shiori/shiori.dart';

/// The sections of the player's settings that a button opens at once.
enum PlayerSection { quality, audio, subtitle, speed, danmaku, sleep, chapters }

/// Builds and presents the unified settings menu (mobile bottom sheet and
/// desktop anchored popup) and its drilldown sections for the anime player.
mixin AnimePlayerSettingsMixin<T extends riv.ConsumerStatefulWidget>
    on
        riv.ConsumerState<T>,
        AnimeMpvBridgeMixin<T>,
        AnimeTrackSelectionMixin<T>,
        AnimePlaybackFailureMixin<T>,
        AnimeSkipMixin<T>,
        AnimeSleepMixin<T> {
  GlobalKey<VideoState> get settingsVideoStateKey;
  ValueNotifier<BoxFit> get settingsFit;
  ValueNotifier<bool> get settingsAutoplayNext;
  bool get settingsSoftwareVideoOutput;
  Future<void> settingsSetPlaybackSpeed(double speed);

  // What the bar's buttons do, which the settings hold too.
  void openSpeed();
  void openSleep();
  void openSubtitleTiming();
  PlayerLines get settingsLines;
  bool get hasBookChapters;
  void openBookChapters();
  void openBookText();
  void lockPlayer();
  ShioriBarAction? skipAction(BuildContext context, int skipLength);

  /// Whether the video fills the screen by turning, as on a phone.
  bool get settingsTurn;
  void fillScreen();
  void arrangeBar();

  /// What an open panel of the picture's settings takes of the player.
  final panelRoom = ValueNotifier(PanelRoom.zero);

  /// Opens [panel] under the picture, keeping the controls up.
  void openPicturePanel(Widget panel);

  bool _includeSubtitles = false;

  /// The stream facts switch in the settings, mirroring its provider.
  final settingsStreamStats = ValueNotifier(false);

  /// The frame on screen, to save, share or make the series' cover.
  Future<void> settingsShareScreenshot(
    BuildContext sheetContext,
    Chapter episode,
  ) => showAnimeShareScreenshotActions(
    sheetContext,
    episode: episode,
    player: trackPlayer,
    currentPosition: skipPosition.value,
    includeSubtitles: () => _includeSubtitles,
    onIncludeSubtitlesChanged: (value) =>
        setState(() => _includeSubtitles = value),
  );

  void _popSettings(BuildContext context) {
    final scope = SettingsDrilldownScope.of(context);
    if (scope != null) {
      scope.done();
    } else {
      Navigator.pop(context);
    }
  }

  Widget _videoQualityWidget(BuildContext context) {
    return VideoQualitySectionWidget(
      videoQuality: buildVideoQualityOptions(
        player: trackPlayer,
        videos: trackVideos,
        isLocal: isLocalForTracks,
      ),
      isLocal: isLocalForTracks,
      localQualityLabel: firstVideoForTracks.quality,
      currentVideo: selectedVideoPrefs.value,
      onSelect: (quality) {
        switchVideo(quality);
      },
      onDone: () => _popSettings(context),
      footer: isLocalForTracks
          ? const []
          : [
              riv.Consumer(
                builder: (context, ref, _) => ShioriSwitchRow(
                  title: context.l10n.auto_server,
                  subtitle: context.l10n.auto_server_info,
                  value: ref.watch(autoServerStateProvider),
                  onChanged: ref.read(autoServerStateProvider.notifier).set,
                ),
              ),
              if (hasOtherSources(settingsEpisode))
                SettingsActionRow(
                  label: context.l10n.release_other_sources,
                  icon: Symbols.travel_explore_rounded,
                  onTap: () {
                    Navigator.pop(context);
                    openOtherSources();
                  },
                ),
            ],
    );
  }

  /// Goes on to [episode], of this title or of another source's.
  void goToEpisode(Chapter next);

  /// Where the viewer is in the file.
  Duration get placeInFile;

  /// Whether the video did not load.
  bool get playbackFailed => false;

  void openOtherSources() => openPicturePanel(
    OtherSources(
      episode: settingsEpisode,
      failed: playbackFailed,
      at: () => placeInFile,
      onOpen: goToEpisode,
    ),
  );

  /// What the failure and hanging cards offer; null for a file of one's own.
  VoidCallback? get otherSourcesAction =>
      !isLocalForTracks && hasOtherSources(settingsEpisode)
      ? openOtherSources
      : null;

  /// Whether there is another sound track to pick.
  bool get settingsSeveralAudios =>
      trackPlayer.state.tracks.audio
              .where((t) => t.id != 'auto' && t.id != 'no')
              .length >
          1 ||
      trackVideos.any((v) => (v.audios?.length ?? 0) > 1);

  /// An entry that does [run] once the settings are out of its way.
  DrilldownSection _does(
    String label,
    IconData icon,
    VoidCallback run, {
    String? shortLabel,
    Widget? glyph,
    SettingsValue? value,
    bool featured = true,
  }) => DrilldownSection(
    label: label,
    shortLabel: shortLabel,
    icon: icon,
    glyph: glyph,
    value: value,
    featured: featured,
    leads: true,
    onTap: (sheet) {
      Navigator.pop(sheet);
      run();
    },
  );

  /// With only what sound needs.
  List<DrilldownSection> _soundEntries(BuildContext context) => [
    if (hasBookChapters)
      _does(
        context.l10n.chapters,
        Symbols.format_list_bulleted_rounded,
        openBookChapters,
        value: (context, show) => ListenableBuilder(
          listenable: fileChapters.changes,
          builder: (context, _) {
            final (:at, :of) = placeInBook;
            return show(at < 0 ? '' : '${at + 1} / $of');
          },
        ),
      ),
    _does(context.l10n.text, Symbols.lyrics_rounded, openBookText),
    _speedSection(context, context.l10n.speed),
    _sleepSection(context, featured: true),
    if (!isDesktop && !isTv)
      _does(context.l10n.lock, Symbols.lock_open_rounded, lockPlayer),
    DrilldownSection(
      label: context.l10n.back_and_forward,
      icon: Symbols.forward_10_rounded,
      value: (context, show) => riv.Consumer(
        builder: (context, ref, _) => show(
          context.l10n.seconds_short(
            ref.watch(defaultDoubleTapToSkipLengthStateProvider),
          ),
        ),
      ),
      contentBuilder: (context) =>
          SkipAmountSection(onDone: () => _popSettings(context)),
    ),
    _openingsSection(context, sound: true),
    if (settingsSeveralAudios) _audioSection(context, context.l10n.audio_track),
    if (!isLocalForTracks && trackVideos.length > 1) _qualitySection(context),
    _autoplaySection(context.l10n.autoplay_next_file),
    if (isDesktop) _shortcutsSection(context, more: false),
    if (!isTv) _arrangeSection(context),
  ];

  DrilldownSection _arrangeSection(BuildContext context) => _does(
    context.l10n.bar_buttons_title,
    Symbols.view_column_rounded,
    arrangeBar,
    featured: false,
  );

  DrilldownSection _qualitySection(
    BuildContext context, {
    bool featured = false,
  }) => DrilldownSection(
    id: PlayerSection.quality,
    label: context.l10n.video_quality,
    icon: Symbols.hd_rounded,
    featured: featured,
    value: (context, show) => ValueListenableBuilder<VideoPrefs?>(
      valueListenable: selectedVideoPrefs,
      builder: (context, v, _) => show(
        shortQualityLabel(
          isLocalForTracks
              ? firstVideoForTracks.quality
              : (v?.videoTrack?.title ?? ''),
        ),
      ),
    ),
    contentBuilder: (context) => _videoQualityWidget(context),
  );

  DrilldownSection _audioSection(
    BuildContext context,
    String label, {
    bool featured = false,
  }) => DrilldownSection(
    id: PlayerSection.audio,
    label: label,
    icon: Symbols.graphic_eq_rounded,
    featured: featured,
    value: (context, show) => _trackValue(
      show,
      () => effectiveAudioTrack?.id == 'no'
          ? ''
          : trackName(
              audioTrackLabel(
                effectiveAudioTrack,
                tracks: trackPlayer.state.tracks.audio,
                numbered: context.l10n.track_number,
              ),
            ),
    ),
    contentBuilder: (context) => _videoAudios(context),
  );

  /// A panel over the bar; a remote, which cannot drag, has a list.
  DrilldownSection _speedSection(BuildContext context, String label) {
    SettingsValue value() =>
        (context, show) => ValueListenableBuilder<double>(
          valueListenable: settingsPlaybackSpeed,
          builder: (context, v, _) => show(speedText(v)),
        );
    if (!isTv) {
      return _does(
        label,
        Symbols.slow_motion_video_rounded,
        openSpeed,
        shortLabel: context.l10n.speed,
        value: value(),
      );
    }
    return DrilldownSection(
      id: PlayerSection.speed,
      label: label,
      shortLabel: context.l10n.speed,
      icon: Symbols.slow_motion_video_rounded,
      featured: true,
      value: value(),
      contentBuilder: (context) => _speedSectionWidget(context),
    );
  }

  DrilldownSection _sleepSection(
    BuildContext context, {
    bool featured = false,
  }) {
    SettingsValue value() =>
        (context, show) => ValueListenableBuilder<int?>(
          valueListenable: playerSleep.minutes,
          builder: (context, minutes, _) => show(switch (minutes) {
            null => context.l10n.off,
            0 => sleepSaid(playerSleep.value!),
            _ => listeningTime(context.l10n, Duration(minutes: minutes)),
          }),
        );
    if (!isTv) {
      return _does(
        context.l10n.book_sleep_timer,
        Symbols.bedtime_rounded,
        openSleep,
        shortLabel: context.l10n.player_sleep,
        value: value(),
        featured: featured,
      );
    }
    return DrilldownSection(
      id: PlayerSection.sleep,
      label: context.l10n.book_sleep_timer,
      shortLabel: context.l10n.player_sleep,
      icon: Symbols.bedtime_rounded,
      featured: featured,
      value: value(),
      contentBuilder: (context) => SleepSectionWidget(
        stops: sleepStops,
        sound: !controlsHasPicture,
        onSet: setSleep,
        onDone: () => _popSettings(context),
      ),
    );
  }

  DrilldownSection _openingsSection(
    BuildContext context, {
    bool sound = false,
  }) {
    // Found by itself, or else what the skip button skips; of a file of
    // sound, what the times set by hand skip.
    Widget value(BuildContext context, Widget Function(String) show) =>
        riv.Consumer(
          builder: (context, ref, _) {
            final auto = ref.watch(enableAutoSkipStateProvider);
            final length = ref.watch(defaultSkipIntroLengthStateProvider);
            return ListenableBuilder(
              listenable: seriesPicks,
              builder: (context, _) {
                final opening = seriesPicks.introLength ?? length;
                String time(int seconds) =>
                    clockTime(Duration(seconds: seconds));
                return show(
                  !sound
                      ? auto
                            ? context.l10n.automaic
                            : time(opening)
                      : seriesPicks.skipOpening
                      ? context.l10n.skip_time(time(opening))
                      : seriesPicks.skipEnding
                      ? context.l10n.skip_time(time(seriesPicks.endingLength))
                      : context.l10n.off,
                );
              },
            );
          },
        );
    Widget content(BuildContext context) => SkipSectionWidget(
      picks: seriesPicks,
      sound: sound,
      episode: settingsEpisode.id,
      onOpeningLength: (seconds) {
        if (trackPlayer.platform case final NativePlayer mpv) {
          unawaited(setMpvInt(mpv, introLengthProperty, seconds));
        }
      },
      title: settingsEpisode.manga.value?.name ?? '',
      report: skipReport,
      position: skipPosition,
      total: skipTotal,
      onShow: pickSkipShow,
      // The dialog takes its row's name.
      onPickOpeningLength: () => pickSkipLength(
        openingLength,
        title: sound
            ? context.l10n.skip_intro_length
            : context.l10n.skip_button_jumps,
      ),
    );
    final label = context.l10n.openings_endings;
    const icon = Symbols.fast_forward_rounded;
    // Marked while the picture plays on in sight.
    if (!sound && !isTv) {
      return _does(
        label,
        icon,
        () => openPicturePanel(
          Builder(
            builder: (context) =>
                PicturePanel(title: label, children: [content(context)]),
          ),
        ),
        value: value,
        featured: false,
      );
    }
    return DrilldownSection(
      label: label,
      icon: icon,
      value: value,
      contentBuilder: content,
    );
  }

  DrilldownSection _autoplaySection(String label) {
    final next = autoPlayNextOf(sound: !controlsHasPicture);
    return DrilldownSection(
      label: label,
      icon: Symbols.autoplay_rounded,
      toggle: settingsAutoplayNext..value = ref.read(next),
      onToggle: (on) {
        if (on != ref.read(next)) ref.read(next.notifier).toggle();
        settingsAutoplayNext.value = on;
      },
    );
  }

  DrilldownSection _shortcutsSection(
    BuildContext context, {
    bool more = true,
  }) => DrilldownSection(
    label: context.l10n.keyboard_shortcuts,
    icon: Symbols.keyboard_rounded,
    more: more,
    leads: true,
    onTap: (sheetContext) {
      Navigator.pop(sheetContext);
      if (!mounted) return;
      showPlayerShortcuts(
        this.context,
        skipIntroSeconds:
            seriesPicks.introLength ??
            ref.read(defaultSkipIntroLengthStateProvider),
        shaders: controlsHasPicture && mpvUseMpvConfig,
        sound: !controlsHasPicture,
        lines: ref.read(learningProvider).lineButtons,
        bindings: ref.read(keyBindingsStateProvider),
      );
    },
  );

  List<DrilldownSection> buildPlayerSettingsEntries(BuildContext context) {
    if (!controlsHasPicture) return _soundEntries(context);
    final hasSubtitleTrack = _computeHasSubtitleTrack();
    return [
      _qualitySection(context, featured: true),
      _audioSection(context, context.l10n.video_audio, featured: true),
      DrilldownSection(
        id: PlayerSection.subtitle,
        label: context.l10n.video_subtitle,
        icon: Symbols.closed_caption_rounded,
        featured: true,
        value: (context, show) => _trackValue(
          show,
          () => effectiveSubtitleTrack?.id == 'no'
              ? ''
              : trackName(subtitleTrackLabel(effectiveSubtitleTrack)),
        ),
        contentBuilder: (context) => _videoSubtitle(context),
      ),
      _speedSection(context, context.l10n.playback_speed),
      _danmakuSection(context),
      DrilldownSection(
        label: context.l10n.video_fit,
        icon: Symbols.aspect_ratio_rounded,
        featured: true,
        value: (context, show) => ValueListenableBuilder<BoxFit>(
          valueListenable: settingsFit,
          builder: (context, fit, _) => show(fitLabel(context.l10n, fit)),
        ),
        contentBuilder: (context) => _fitSectionWidget(context),
      ),
      ?_skipSection(context),
      if (!isTv)
        _does(
          settingsTurn ? context.l10n.bar_rotate : context.l10n.fullscreen,
          settingsTurn
              ? Symbols.screen_rotation_rounded
              : Symbols.fullscreen_rounded,
          fillScreen,
          shortLabel: settingsTurn ? null : context.l10n.player_full,
        ),
      _sleepSection(context),
      _openingsSection(context),
      _autoplaySection(context.l10n.autoplay_next),
      DrilldownSection(
        label: context.l10n.stream_stats,
        icon: Symbols.speed_rounded,
        more: true,
        toggle: settingsStreamStats..value = ref.read(streamStatsStateProvider),
        onToggle: (on) {
          ref.read(streamStatsStateProvider.notifier).set(on);
          settingsStreamStats.value = on;
        },
      ),
      if (!isTv) ...[
        _does(
          context.l10n.subtitle_appearance,
          Symbols.text_fields_rounded,
          () => openPicturePanel(
            SubtitleLookPanel(
              useLibass: mpvUseLibass,
              hasSubtitleTrack: hasSubtitleTrack,
            ),
          ),
          featured: false,
        ),
        _does(
          context.l10n.video_filters,
          Symbols.tune_rounded,
          () => openPicturePanel(
            Builder(
              builder: (context) => PicturePanel(
                title: context.l10n.video_filters,
                children: [_filtersSection()],
              ),
            ),
          ),
          featured: false,
        ),
      ] else ...[
        DrilldownSection(
          label: context.l10n.subtitle_appearance,
          icon: Symbols.text_fields_rounded,
          contentBuilder: (context) =>
              _appearanceSectionWidget(context, hasSubtitleTrack),
        ),
        DrilldownSection(
          label: context.l10n.video_filters,
          icon: Symbols.tune_rounded,
          contentBuilder: (context) => _filtersSection(),
        ),
      ],
      if (!isTv) ...[
        _does(
          context.l10n.learning,
          Symbols.school_rounded,
          () => openPicturePanel(
            LearningPanel(lines: settingsLines, delay: mpvSubDelayController),
          ),
          featured: false,
        ),
        _does(
          context.l10n.danmaku_find,
          Symbols.travel_explore_rounded,
          openDanmakuSearch,
          featured: false,
        ),
        _arrangeSection(context),
      ],
      if (mpvChapterMarks.value.isNotEmpty)
        DrilldownSection(
          id: PlayerSection.chapters,
          label: context.l10n.chapters,
          icon: Symbols.bookmarks_rounded,
          more: true,
          value: (context, show) => ValueListenableBuilder<int?>(
            valueListenable: mpvCurrentChapterMark,
            builder: (context, i, _) => show(
              i == null
                  ? ''
                  : mpvChapterMarks.value.elementAtOrNull(i)?.$1 ?? '',
            ),
          ),
          contentBuilder: (context) => _chaptersSectionWidget(context),
        ),
      if (mpvUseMpvConfig)
        DrilldownSection(
          label: context.l10n.shaders,
          icon: Symbols.auto_fix_high_rounded,
          more: true,
          value: (context, show) => ValueListenableBuilder<String>(
            valueListenable: mpvSelectedShader,
            builder: (context, shader, _) =>
                show(shader.isEmpty ? context.l10n.off : shader),
          ),
          contentBuilder: (context) => _shadersSectionWidget(context),
        ),
      if (mpvUseMpvConfig)
        DrilldownSection(
          label: context.l10n.statistics,
          icon: Symbols.monitoring_rounded,
          more: true,
          contentBuilder: (context) => _statsSectionWidget(context),
        ),
      if (mpvUseMpvConfig && (mpvCustomButtons.value?.isNotEmpty ?? false))
        DrilldownSection(
          label: context.l10n.custom_buttons,
          icon: Symbols.smart_button_rounded,
          more: true,
          contentBuilder: (context) => _customButtonsSectionWidget(context),
        ),
      if (isDesktop) _shortcutsSection(context),
      if (!isDesktop)
        DrilldownSection(
          label: context.l10n.share,
          icon: Icons.adaptive.share,
          more: true,
          onTap: (sheetContext) {
            unawaited(settingsShareScreenshot(sheetContext, settingsEpisode));
          },
        ),
    ];
  }

  /// Stands whether or not the episode has comments, so that they can be
  /// switched on where only other sites have them.
  DrilldownSection _danmakuSection(BuildContext context) {
    final l10n = context.l10n;
    Widget state(BuildContext context, Widget Function(String) show) =>
        riv.Consumer(
          builder: (context, ref, _) => show(
            ref.watch(danmakuOptionsStateProvider.select((o) => o.enabled))
                ? context.l10n.on
                : context.l10n.off,
          ),
        );
    final comments = ref.read(episodeDanmakuProvider(settingsEpisode));
    if (comments.hasError) {
      return _does(
        l10n.danmaku,
        Symbols.refresh_rounded,
        loadDanmakuAgain,
        value: (context, show) => show(context.l10n.retry),
      );
    }
    if (!isTv) {
      return _does(
        l10n.danmaku,
        Symbols.chat_rounded,
        _openDanmakuPanel,
        glyph: const Center(child: DanmakuGlyph()),
        value: state,
      );
    }
    return DrilldownSection(
      id: PlayerSection.danmaku,
      label: l10n.danmaku,
      icon: Symbols.chat_rounded,
      glyph: const Center(child: DanmakuGlyph()),
      featured: true,
      value: state,
      contentBuilder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DanmakuSettingsSection(),
          DanmakuElsewhereRow(
            episode: settingsEpisode,
            onTap: () {
              Navigator.pop(context);
              openDanmakuSearch();
            },
          ),
        ],
      ),
    );
  }

  /// The skip button of the bar, whatever a custom one makes of it.
  DrilldownSection? _skipSection(BuildContext context) {
    final action = skipAction(
      context,
      seriesPicks.introLength ?? ref.read(defaultSkipIntroLengthStateProvider),
    );
    if (action == null) return null;
    final value = action.value;
    return _does(
      action.name,
      Symbols.fast_forward_rounded,
      action.onPressed!,
      shortLabel: action.label,
      value: value == null ? null : (context, show) => show(value),
    );
  }

  void _openDanmakuPanel() => openPicturePanel(
    DanmakuPanel(picks: seriesPicks, episode: settingsEpisode),
  );

  void openDanmakuSearch() =>
      openPicturePanel(DanmakuFind(episode: settingsEpisode));

  Widget _filtersSection() => VideoFiltersSection(
    available: availableVideoFilters(
      softwareOutput: settingsSoftwareVideoOutput,
    ),
    onApply: (filter, value) => (trackPlayer.platform as NativePlayer)
        .setProperty(filter.mpvProperty, '$value'),
  );

  void loadDanmakuAgain() =>
      ref.invalidate(getDanmakuProvider(episode: settingsEpisode));

  /// [label] read again whenever the tracks change.
  Widget _trackValue(
    Widget Function(String value) show,
    String Function() label,
  ) => StreamBuilder<Track>(
    stream: trackPlayer.stream.track,
    initialData: trackPlayer.state.track,
    builder: (context, _) {
      final name = label();
      return show(name.isEmpty ? context.l10n.off : name);
    },
  );

  Future<void> openPlayerSettings(
    BuildContext context, {
    PlayerSection? section,
  }) async {
    await syncActiveAudioTrackFromMpv();
    await syncActiveSubtitleTrackFromMpv();
    if (!context.mounted) return;
    if (section == PlayerSection.danmaku && !isTv) return _openDanmakuPanel();
    final entries = buildPlayerSettingsEntries(context);
    if (isDesktop) {
      await showDesktopPlayerSettingsMenu(
        context,
        title: context.l10n.settings,
        entries: entries,
        opened: section,
      );
      if (mounted) setState(() {});
      return;
    }
    // Under a sheet a picture would play on unseen; sound goes on.
    final covered = controlsHasPicture && !playerSettingsOpenBeside(context);
    final wasPlaying = covered && trackPlayer.state.playing;
    if (covered) trackPlayer.pause();
    await showUnifiedPlayerSettings(
      context,
      title: context.l10n.settings,
      entries: entries,
      opened: section,
    );
    if (!mounted) return;
    setState(() {});
    if (wasPlaying) trackPlayer.play();
  }

  bool _computeHasSubtitleTrack() {
    final realPlayerTracks = trackPlayer.state.tracks.subtitle.where(
      (e) =>
          e.id != 'auto' &&
          e.id != 'no' &&
          (e.title ?? e.language ?? e.channels ?? '').isNotEmpty,
    );
    final hasSourceTracks = trackVideos.any(
      (v) => (v.subtitles?.isNotEmpty ?? false),
    );
    return realPlayerTracks.isNotEmpty || hasSourceTracks;
  }

  Widget _appearanceSectionWidget(BuildContext context, bool hasSubtitleTrack) {
    return AppearanceSectionWidget(
      useLibass: mpvUseLibass,
      hasSubtitleTrack: hasSubtitleTrack,
    );
  }

  Widget _chaptersSectionWidget(BuildContext context) {
    return ChaptersSectionWidget(
      chapterMarks: mpvChapterMarks.value,
      currentChapterMark: mpvCurrentChapterMark,
      onSeek: (ms) => trackPlayer.seek(Duration(milliseconds: ms)),
      onDone: () => _popSettings(context),
    );
  }

  Widget _speedSectionWidget(BuildContext context) {
    return SpeedSectionWidget(
      playbackSpeed: settingsPlaybackSpeed,
      onSelect: settingsSetPlaybackSpeed,
      onDone: () => _popSettings(context),
    );
  }

  Widget _fitSectionWidget(BuildContext context) {
    return FitSectionWidget(
      fit: settingsFit,
      onSelect: (fit) {
        settingsFit.value = fit;
        settingsVideoStateKey.currentState?.update(fit: fit);
      },
      onDone: () => _popSettings(context),
    );
  }

  Widget _shadersSectionWidget(BuildContext context) {
    return ShadersSectionWidget(
      selectedShader: mpvSelectedShader,
      onSelect: (arg) => (trackPlayer.platform as NativePlayer).command([
        "script-message",
        arg,
      ]),
      onDone: () => _popSettings(context),
    );
  }

  Widget _statsSectionWidget(BuildContext context) {
    return StatsSectionWidget(
      onSelect: (arg) => (trackPlayer.platform as NativePlayer).command([
        "script-binding",
        arg,
      ]),
      onDone: () => _popSettings(context),
    );
  }

  Widget _customButtonsSectionWidget(BuildContext context) {
    return CustomButtonsSectionWidget(
      customButtons: mpvCustomButtons,
      onSelect: (btn) => (trackPlayer.platform as NativePlayer).command([
        "script-message",
        "call_button_${btn.id}",
      ]),
      onDone: () => _popSettings(context),
    );
  }

  Widget _videoSubtitle(BuildContext context) {
    return SubtitleSectionWidget(
      player: trackPlayer,
      video: firstVideoForTracks,
      isLocal: isLocalForTracks,
      effectiveSubtitleTrack: effectiveSubtitleTrack,
      isTrackSelected: isSubtitleTrackSelected,
      onSetSubtitleTrack: pickSubtitleTrack,
      onAddSubtitleTrack: addSubtitleTrack,
      onTiming: () {
        Navigator.pop(context);
        openSubtitleTiming();
      },
      onSearch: () {
        Navigator.pop(context);
        openFindSubtitles();
      },
      second: switch (settingsLines.second) {
        null => null,
        final track => subtitleTrackLabel(
          SubtitleTrack(track.id ?? '', track.title, track.language),
        ),
      },
      onSecond: () {
        Navigator.pop(context);
        openFindSubtitles(second: true);
      },
      onDone: () => _popSettings(context),
    );
  }

  /// The subtitle search under the picture, or the second line's choice.
  void openFindSubtitles({bool second = false}) => openPicturePanel(
    FindSubtitlesPanel(
      episode: settingsEpisode,
      isLocal: isLocalForTracks,
      player: trackPlayer,
      lines: settingsLines,
      second: second,
      onFirst: (track) async {
        await (track.id == 'no'
            ? pickSubtitleTrack(track)
            : addSubtitleTrack(track));
        if (mounted) setState(() {});
      },
    ),
  );

  Widget _videoAudios(BuildContext context) {
    return AudioSectionWidget(
      audioOptions: buildUniqueAudioOptions(
        player: trackPlayer,
        video: firstVideoForTracks,
        numbered: context.l10n.track_number,
      ),
      effectiveAudioTrack: effectiveAudioTrack,
      isTrackSelected: isAudioTrackSelected,
      onSelect: pickAudioTrack,
      onDone: () => _popSettings(context),
      audioDelayController: controlsHasPicture ? mpvAudioDelayController : null,
    );
  }
}
