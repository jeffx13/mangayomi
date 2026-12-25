import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:mangayomi/models/bar_buttons.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/modules/player/mixins/anime_mpv_bridge_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_controls_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_settings_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_sleep_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/player/utils/always_on_top.dart';
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/utils/player_labels.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/player/widgets/book_chapters.dart';
import 'package:mangayomi/modules/player/widgets/desktop.dart';
import 'package:mangayomi/modules/player/widgets/mobile_player_controls_layout.dart';
import 'package:mangayomi/modules/player/widgets/play_or_pause_button.dart';
import 'package:mangayomi/modules/player/widgets/sound_page.dart';
import 'package:mangayomi/modules/player/widgets/player_panel.dart';
import 'package:mangayomi/modules/player/widgets/player_shortcut_pills.dart';
import 'package:mangayomi/modules/player/widgets/settings/settings_rows.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_timing.dart';
import 'package:mangayomi/modules/reader_common/widgets/btn_chapter_list_dialog.dart';
import 'package:mangayomi/modules/widgets/bar_buttons_sheet.dart';
import 'package:mangayomi/modules/widgets/over_bar.dart';
import 'package:mangayomi/modules/widgets/sleep_panel.dart';
import 'package:mangayomi/modules/widgets/speed_panel.dart';
import 'package:mangayomi/providers/bar_buttons_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/speed_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

/// The player's bar: every action the screen has, as the person arranged
/// them. The settings hold them all; the TV keeps its pills.
mixin AnimePlayerBarMixin<T extends riv.ConsumerStatefulWidget>
    on
        riv.ConsumerState<T>,
        AlwaysOnTopStateMixin<T>,
        AnimeMpvBridgeMixin<T>,
        AnimeTrackSelectionMixin<T>,
        AnimeSleepMixin<T>,
        AnimePlayerSettingsMixin<T>,
        AnimePlayerControlsMixin<T> {
  Future<void> setPlaybackSpeed(double speed);

  /// Whether a panel is open over the bar, which keeps the controls up.
  final ValueNotifier<bool> controlsHeld = ValueNotifier(false);

  final GlobalKey _barKey = GlobalKey();

  @override
  void dispose() {
    controlsHeld.dispose();
    super.dispose();
  }

  /// A desktop's settings open at the bar, a phone's from the page, whose
  /// theme is the app's.
  void _openSettings([PlayerSection? section]) => unawaited(
    openPlayerSettings(
      isDesktop ? _barKey.currentContext ?? context : context,
      section: section,
    ),
  );

  /// Opens [child] on glass over the bar, which stays, as what plays does.
  Future<void> _overBar(Widget child, {double maxWidth = 420}) async {
    if (controlsHeld.value) return;
    controlsHeld.value = true;
    await showOverBar(
      context,
      bar: _placeOfBar,
      glass: (context, shown, child) => PlayerPanel(
        maxWidth: maxWidth,
        padding: EdgeInsets.zero,
        opacity: shown,
        child: child,
      ),
      child: child,
    );
    if (mounted) controlsHeld.value = false;
  }

  /// Where the bar stands, with the timeline over it where both are on one
  /// glass, as wide as that is on a phone.
  Rect? _placeOfBar(RenderBox screen) {
    final bar = placeOf(_barKey, screen);
    if (bar == null) return null;
    Rect? glass;
    _barKey.currentContext!.visitAncestorElements((element) {
      if (element.widget is! PlayerPanel) return true;
      final box = element.renderObject! as RenderBox;
      glass = box.localToGlobal(Offset.zero, ancestor: screen) & box.size;
      return false;
    });
    return switch (glass) {
      null => bar,
      final glass when isDesktop => Rect.fromLTRB(
        bar.left,
        glass.top,
        bar.right,
        glass.bottom,
      ),
      final glass => glass,
    };
  }

  @override
  void openSpeed() => unawaited(
    _overBar(
      SpeedPanel(
        speed: settingsPlaybackSpeed,
        usual: ref.read(defaultPlayBackSpeedStateProvider),
        onSet: (speed) => unawaited(settingsSetPlaybackSpeed(speed)),
        onDrag: (speed) => unawaited(setPlaybackSpeed(speed)),
      ),
    ),
  );

  /// While the timer is off, a tap on the moon starts the time it had last.
  @override
  void openSleep() {
    if (playerSleep.value == null) startLastSleep();
    unawaited(
      _overBar(
        SleepPanel(timer: playerSleep, stops: sleepStops, onSet: setSleep),
      ),
    );
  }

  @override
  void openSubtitleTiming() => unawaited(
    _overBar(
      SubtitleTiming(
        delay: mpvSubDelayController,
        speed: mpvSubSpeedController,
      ),
    ),
  );

  /// What plays now, which a finger held on a file of sound doubles.
  double get _speedShown {
    final set = settingsPlaybackSpeed.value;
    if (!_sound || backgroundRemote != null) return set;
    final rate = mpvBridgePlayer.state.rate;
    return rate > set ? rate : set;
  }

  /// Whether the file of sound has its page; the TV keeps its own.
  bool get _sound => !isTv && !controlsHasPicture;

  BarOf get _bar => _sound ? BarOf.audio : BarOf.player;

  /// Rebuilds [builder] with every button the screen has now.
  Widget _withActions(
    Widget Function(BuildContext context, List<ShioriBarAction> actions)
    builder,
  ) => riv.Consumer(
    builder: (context, ref, _) {
      final told = _told(ref.watch);
      return StreamBuilder<double>(
        stream: mpvBridgePlayer.stream.rate,
        builder: (context, _) => StreamBuilder<Track>(
          stream: mpvBridgePlayer.stream.track,
          builder: (context, _) => ListenableBuilder(
            listenable: Listenable.merge([
              seriesPicks,
              mpvCustomButton,
              selectedVideoPrefs,
              settingsPlaybackSpeed,
              playerSleep.minutes,
              fileChapters.changes,
            ]),
            builder: (context, _) => builder(context, _actions(context, told)),
          ),
        ),
      );
    },
  );

  /// What the buttons ask providers for, which [read] watches or reads.
  _Told _told(S Function<S>(ProviderListenable<S> provider) read) => (
    skipLength: read(defaultSkipIntroLengthStateProvider),
    fullscreen: read(fullscreenProvider),
    comments: read(getDanmakuProvider(episode: settingsEpisode)),
    commentsOn: read(danmakuOptionsStateProvider.select((o) => o.enabled)),
  );

  List<ShioriBarAction> _actions(BuildContext context, _Told told) {
    final l10n = context.l10n;
    final (:skipLength, :fullscreen, :comments, :commentsOn) = told;
    return [
      if (_sound) ..._soundActions(context),
      // Over a video it has its own place.
      if (!isDesktop && _sound)
        ShioriBarAction(
          id: 'lock',
          icon: const Icon(Symbols.lock_open_rounded),
          label: l10n.lock,
          onPressed: lockPlayer,
        ),
      if (!_sound) ?skipAction(context, seriesPicks.introLength ?? skipLength),
      if (!_sound && comments.hasError)
        ShioriBarAction(
          id: 'danmaku',
          icon: const Icon(Symbols.refresh_rounded),
          label: l10n.danmaku,
          tooltip: l10n.danmaku_failed,
          onPressed: comments.isLoading ? null : loadDanmakuAgain,
        )
      else if (!_sound && (comments.value?.isNotEmpty ?? false))
        ShioriBarAction(
          id: 'danmaku',
          icon: const _DanmakuGlyph(),
          label: l10n.danmaku,
          on: commentsOn,
          onPressed: () => ref
              .read(danmakuOptionsStateProvider.notifier)
              .set((o) => o.enabled = !commentsOn),
          onHold: () => _openSettings(PlayerSection.danmaku),
        ),
      ..._trackActions(context),
      ShioriBarAction(
        id: 'speed',
        icon: const Icon(Symbols.slow_motion_video_rounded),
        value: speedText(_speedShown),
        on: _speedShown == settingsPlaybackSpeed.value ? null : true,
        label: l10n.speed,
        tooltip: l10n.playback_speed,
        onPressed: openSpeed,
      ),
      if (!_sound)
        ShioriBarAction(
          id: 'fit',
          icon: const Icon(Symbols.aspect_ratio_rounded),
          label: l10n.video_fit,
          onPressed: controlsChangeFit,
        ),
      ShioriBarAction(
        id: 'settings',
        icon: const Icon(Symbols.tune_rounded),
        label: l10n.settings,
        onPressed: _openSettings,
      ),
      if (!isTv && !_sound)
        ShioriBarAction(
          id: 'full',
          // A phone turns to fill the screen; elsewhere it grows.
          icon: Icon(
            settingsTurn
                ? Symbols.screen_rotation_rounded
                : fullscreen
                ? Symbols.fullscreen_exit_rounded
                : Symbols.fullscreen_rounded,
          ),
          label: settingsTurn ? l10n.bar_rotate : l10n.player_full,
          tooltip: settingsTurn ? l10n.bar_rotate : l10n.fullscreen,
          onPressed: fillScreen,
        ),
    ];
  }

  @override
  void fillScreen() =>
      unawaited(controlsToggleFullscreen(ref.read(fullscreenProvider)));

  @override
  void lockPlayer() {
    HapticFeedback.lightImpact();
    controlsIsLocked.value = true;
  }

  @override
  void arrangeBar() => unawaited(
    showBarButtonsSheet(context, _bar, _actions(context, _told(ref.read))),
  );

  /// The custom button when it is on, else one that skips [skipLength]
  /// seconds; a hold changes the length, or is the custom one's second action.
  @override
  ShioriBarAction? skipAction(BuildContext context, int skipLength) {
    final ActiveCustomButton? custom = mpvCustomButton.value;
    if (!(custom?.visible ?? true)) return null;
    final title = custom?.currentTitle;
    final seconds = title == null ? skipLength : titleSeconds(title);
    return ShioriBarAction(
      id: 'skip',
      icon: const Icon(Symbols.fast_forward_rounded),
      value: seconds == null ? null : '+$seconds',
      // A title that is no count of seconds is the button's name.
      label: seconds == null ? title! : context.l10n.player_skip,
      tooltip: seconds == null
          ? title
          : context.l10n.shortcut_seek_forward(seconds),
      onPressed: custom?.onPress ?? () => unawaited(mpvSeekBy(skipLength)),
      onHold:
          custom?.onLongPress ?? () => unawaited(pickSkipLength(skipLength)),
    );
  }

  List<ShioriBarAction> _soundActions(BuildContext context) {
    final l10n = context.l10n;
    final minutes = playerSleep.value?.minutes;
    return [
      if (hasBookChapters)
        ShioriBarAction(
          id: 'chapters',
          icon: const Icon(Symbols.format_list_bulleted_rounded),
          label: l10n.chapters,
          onPressed: openBookChapters,
        ),
      ShioriBarAction(
        id: 'sleep',
        icon: SleepGlyph(playerSleep),
        label: l10n.player_sleep,
        tooltip: minutes == null
            ? l10n.book_sleep_timer
            : '${l10n.book_sleep_timer}: ${l10n.duration_minutes(minutes)}',
        onPressed: openSleep,
      ),
    ];
  }

  @override
  bool get hasBookChapters =>
      fileChapters.apply ||
      controlsHasNextEpisode ||
      mpvStreamController.hasPreviousEpisode;

  /// The files of a book and the chapters inside them, over the player, which
  /// plays on.
  @override
  Future<void> openBookChapters() => showReaderPanel(
    context,
    title: context.l10n.chapters,
    child: ListenableBuilder(
      // Another file has another length: the book goes on under its list.
      listenable: skipTotal,
      builder: (panel, _) => BookChapters(
        episode: settingsEpisode,
        chapters: fileChapters,
        player: mpvBridgePlayer,
        sleep: sleepPlace,
        onOpen: goToEpisode,
        onDone: () => Navigator.pop(panel),
      ),
    ),
  );

  void goToEpisode(Chapter next);
  bool get onIpad;
  Duration get placeInFile;

  @override
  bool get settingsTurn => !isDesktop && !onIpad;

  /// The page of a file of sound, around the controls' own parts.
  Widget soundPage(
    Widget top,
    Widget buttons,
    Widget bar, {
    Widget? captions,
    bool locked = false,
  }) => SoundPage(
    captions: captions,
    episode: settingsEpisode,
    chapters: fileChapters,
    player: mpvBridgePlayer,
    place: () => placeInFile,
    speed: settingsPlaybackSpeed,
    sleepMark: sleepMark,
    top: top,
    buttons: buttons,
    bar: bar,
    locked: locked,
    onChapters: openBookChapters,
    onTitle: openTitle,
  );

  List<ShioriBarAction> _trackActions(BuildContext context) {
    final l10n = context.l10n;
    final quality = shortQualityLabel(
      selectedVideoPrefs.value?.videoTrack?.title ??
          trackVideos.firstOrNull?.quality ??
          '',
    );
    final audio = effectiveAudioTrack;
    final named =
        audio != null &&
        audio.id != 'no' &&
        !const ['', 'None'].contains(audioTrackLabel(audio));
    return [
      if (trackVideos.length > 1 && !(_sound && isLocalForTracks))
        ShioriBarAction(
          id: 'quality',
          icon: const Icon(Symbols.hd_rounded),
          value: quality.isEmpty ? null : quality,
          label: l10n.video_quality,
          onPressed: () => _openSettings(PlayerSection.quality),
        ),
      if (!_sound)
        ShioriBarAction(
          id: 'subtitle',
          icon: const Icon(Symbols.closed_caption_rounded),
          label: l10n.video_subtitle,
          onPressed: () => _openSettings(PlayerSection.subtitle),
        ),
      if (_sound
          ? settingsSeveralAudios
          : named ||
                mpvBridgePlayer.state.tracks.audio.length > 1 ||
                trackVideos.any((v) => (v.audios?.length ?? 0) > 1))
        ShioriBarAction(
          id: 'audio',
          icon: const Icon(Symbols.graphic_eq_rounded),
          label: l10n.video_audio,
          onPressed: () => _openSettings(PlayerSection.audio),
        ),
    ];
  }

  Widget mobileBottomButtonBar(BuildContext context) {
    final bar = _withActions(
      (_, actions) => ChosenActionBar(
        key: _barKey,
        bar: _bar,
        actions: actions,
        over: context,
      ),
    );
    if (_sound || usesCompactPortraitControls(context)) return bar;
    return Row(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: chapterMarkWidget(),
        ),
        Expanded(child: bar),
      ],
    );
  }

  /// What moves through the videos on the left, the bar on the right.
  Widget desktopBottomButtonBar(BuildContext context) {
    // Its page has the buttons that move through it, so only the volume joins
    // the bar.
    if (_sound) {
      return Row(
        children: [
          CustomMaterialDesktopVolumeButton(
            controller: controlsVideoController,
          ),
          Expanded(child: mobileBottomButtonBar(context)),
        ],
      );
    }
    final skipDuration = ref.watch(defaultDoubleTapToSkipLengthStateProvider);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              textDirection: TextDirection.ltr,
              children: [
                previousOrNextButton(next: false),
                desktopSeekButton(context, -skipDuration),
                CustomPlayOrPauseButton(controller: controlsVideoController),
                desktopSeekButton(context, skipDuration),
                previousOrNextButton(next: true),
                CustomMaterialDesktopVolumeButton(
                  controller: controlsVideoController,
                ),
                ValueListenableBuilder(
                  valueListenable: controlsTempPosition,
                  builder: (context, value, child) =>
                      CustomMaterialDesktopPositionIndicator(
                        delta: value,
                        controller: controlsVideoController,
                      ),
                ),
                chapterMarkWidget(),
                if (isTv) danmakuButton(),
              ],
            ),
          ),
        ),
        Flexible(
          child: isTv
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  child: _tvPills(context),
                )
              : _withActions(
                  (context, actions) => riv.Consumer(
                    builder: (context, ref, _) => ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth:
                            ShioriSpace.s32 *
                            2 *
                            ref
                                .watch(barButtonsProvider(_bar))
                                .shownOf(actions)
                                .length,
                      ),
                      child: ChosenActionBar(
                        key: _barKey,
                        bar: _bar,
                        actions: actions,
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _tvPills(BuildContext context) => PlayerShortcutPills(
    videos: trackVideos,
    video: selectedVideoPrefs,
    player: mpvBridgePlayer,
    subtitleTrack: () => effectiveSubtitleTrack,
    audioTrack: () => effectiveAudioTrack,
    playbackSpeed: settingsPlaybackSpeed,
    fit: settingsFit,
    onQuality: (context) =>
        openPlayerSettings(context, section: PlayerSection.quality),
    onSubtitles: (context) =>
        openPlayerSettings(context, section: PlayerSection.subtitle),
    onAudio: (context) =>
        openPlayerSettings(context, section: PlayerSection.audio),
    onSpeed: (context) =>
        openPlayerSettings(context, section: PlayerSection.speed),
    onSettings: openPlayerSettings,
    onChangeFit: controlsChangeFit,
  );

  /// The TV's skip button, over its panel.
  Widget seekToWidget() {
    final defaultSkipIntroLength = ref.watch(
      defaultSkipIntroLengthStateProvider,
    );
    return ListenableBuilder(
      listenable: Listenable.merge([seriesPicks, mpvCustomButton]),
      builder: (context, _) {
        final action = skipAction(
          context,
          seriesPicks.introLength ?? defaultSkipIntroLength,
        );
        if (action == null) return const SizedBox.shrink();
        return PlayerPillButton(
          icon: Symbols.fast_forward_rounded,
          label: mpvCustomButton.value?.currentTitle ?? action.value,
          tooltip: action.name,
          onTap: action.onPressed!,
          onLongPress: action.onHold,
        );
      },
    );
  }

  /// The TV's 弹, lit while comments are shown; a long press opens their
  /// settings. Only shown for episodes with comments.
  Widget danmakuButton() => riv.Consumer(
    builder: (context, ref, _) {
      const gap = EdgeInsets.symmetric(horizontal: ShioriSpace.s4);
      final provider = getDanmakuProvider(episode: settingsEpisode);
      final comments = ref.watch(provider);
      if (comments.hasError) {
        // The error stays while it tries again: dimmed until then.
        return Padding(
          padding: gap,
          child: IgnorePointer(
            ignoring: comments.isLoading,
            child: Opacity(
              opacity: comments.isLoading ? Alphas.disabled : 1,
              child: PlayerPillButton(
                icon: Symbols.refresh_rounded,
                label: '弹',
                tooltip: context.l10n.danmaku_failed,
                semanticsValue: context.l10n.off,
                onTap: () => ref.invalidate(provider),
              ),
            ),
          ),
        );
      }
      if (comments.value?.isEmpty ?? true) return const SizedBox.shrink();
      final on = ref.watch(
        danmakuOptionsStateProvider.select((o) => o.enabled),
      );
      return Padding(
        padding: gap,
        child: PlayerPillButton(
          label: '弹',
          tooltip: context.l10n.danmaku,
          active: on,
          semanticsValue: on ? context.l10n.on : context.l10n.off,
          onTap: () => ref
              .read(danmakuOptionsStateProvider.notifier)
              .set((o) => o.enabled = !on),
          onLongPress: () =>
              openPlayerSettings(context, section: PlayerSection.danmaku),
        ),
      );
    },
  );
}

typedef _Told = ({
  int skipLength,
  bool fullscreen,
  riv.AsyncValue<List<Danmaku>> comments,
  bool commentsOn,
});

/// 弹 in an icon's place, in its size and color.
class _DanmakuGlyph extends StatelessWidget {
  const _DanmakuGlyph();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return Text(
      '弹',
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: theme.size! * 0.8,
        height: 1,
        fontWeight: FontWeight.w700,
        color: theme.color,
      ),
    );
  }
}
