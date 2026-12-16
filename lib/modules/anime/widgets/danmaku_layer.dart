import 'dart:async';
import 'dart:math';

import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/modules/anime/utils/player_labels.dart';
import 'package:mangayomi/modules/anime/utils/series_picks.dart';
import 'package:mangayomi/modules/anime/widgets/settings/settings_rows.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

/// The episode's bullet comments over the video, under the controls. They
/// follow the video's clock: they stop with it, restart after a seek, and
/// move faster at higher speeds.
class DanmakuLayer extends ConsumerStatefulWidget {
  const DanmakuLayer({
    super.key,
    required this.player,
    required this.episode,
    required this.fit,
    required this.picks,
  });

  final Player player;
  final Chapter episode;
  final BoxFit fit;

  /// The series' picks, whose comment delay shifts the comments.
  final SeriesPicks picks;

  @override
  ConsumerState<DanmakuLayer> createState() => _DanmakuLayerState();
}

class _DanmakuLayerState extends ConsumerState<DanmakuLayer>
    with WidgetsBindingObserver {
  DanmakuController? _controller;
  List<Danmaku>? _all;
  Object? _filterKey;
  final _cursor = DanmakuCursor();
  bool _visible = true;
  Object? _optionKey;
  late final List<StreamSubscription> _subscriptions;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cursor.delay = widget.picks.commentDelaySecs;
    widget.picks.addListener(_onDelay);
    final stream = widget.player.stream;
    void rebuild(_) {
      if (mounted) setState(() {});
    }

    _subscriptions = [
      stream.position.listen(_onPosition),
      stream.playing.listen((_) => _syncRunning()),
      stream.buffering.listen((_) => _syncRunning()),
      stream.rate.listen(rebuild),
      stream.width.listen(rebuild),
      stream.height.listen(rebuild),
    ];
  }

  @override
  void dispose() {
    widget.picks.removeListener(_onDelay);
    WidgetsBinding.instance.removeObserver(this);
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  void _syncRunning() {
    final state = widget.player.state;
    if (state.playing && !state.buffering) {
      _controller?.resume();
    } else {
      _controller?.pause();
    }
  }

  // Places the comments already on screen as a seek does.
  void _onDelay() {
    _cursor.delay = widget.picks.commentDelaySecs;
    _onPosition(widget.player.state.position);
  }

  void _onPosition(Duration position) {
    final controller = _controller;
    if (controller == null || !_visible) return;
    final options = ref.read(danmakuOptionsStateProvider);
    _cursor.advance(
      position.inMilliseconds / 1000,
      scrollSecs: _scrollSecs(options),
      staticSecs: _staticSecs,
      cap: options.maxOnScreen,
      onScreen: () =>
          controller.scrollDanmaku.length + controller.staticDanmaku.length,
      clear: controller.clear,
      add: (d, elapsed) => controller.addDanmaku(
        DanmakuContentItem(
          d.text,
          color: Color(0xFF000000 | d.color),
          type: switch (d.mode) {
            4 => DanmakuItemType.bottom,
            5 => DanmakuItemType.top,
            _ => DanmakuItemType.scroll,
          },
          isColorful: d.colorful,
        ),
        elapsed: elapsed,
      ),
    );
  }

  // Frames stop while the app is hidden but the clock goes on; coming back
  // resyncs instead of replaying what was skipped. A window that merely lost
  // focus keeps drawing.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final visible =
        state != AppLifecycleState.hidden &&
        state != AppLifecycleState.paused &&
        state != AppLifecycleState.detached;
    if (visible == _visible) return;
    _visible = visible;
    if (!visible) _cursor.unsync();
  }

  // How long a comment stays on screen, in the video's time.
  double _scrollSecs(DanmakuOptions o) => 10 * 100 / o.speedPct;
  static const _staticSecs = 5.0;

  DanmakuOption _option(DanmakuOptions o, double videoHeight, double rate) {
    // AoWave's 48 px at 1080p, kept readable on a phone held upright.
    final base = (videoHeight * 48 / 1080).clamp(14.0, 40.0);
    return DanmakuOption(
      fontSize: base * o.fontScalePct / 100,
      fontWeight: o.bold ? 6 : 3,
      area: o.areaPct / 100,
      duration: _scrollSecs(o) / rate,
      staticDuration: _staticSecs / rate,
      opacity: o.opacityPct / 100,
      hideScroll: o.blockScroll,
      hideTop: o.blockTop,
      hideBottom: o.blockBottom,
      strokeWidth: const [0.0, 1.5, 3.0][o.outline.clamp(0, 2)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(danmakuOptionsStateProvider);
    final all =
        ref.watch(getDanmakuProvider(episode: widget.episode)).value ??
        const <Danmaku>[];
    // None before the video has a size: it would lay them over the loading
    // screen, at the screen's size.
    final state = widget.player.state;
    final width = state.width, height = state.height;
    if (!options.enabled || all.isEmpty || width == null || height == null) {
      _controller = null;
      _cursor.unsync();
      return const SizedBox.shrink();
    }
    final filterKey = (
      options.blockScroll,
      options.blockTop,
      options.blockBottom,
      options.blockColour,
      options.blockRepeat,
      options.minWeight,
    );
    if (!identical(all, _all) || filterKey != _filterKey) {
      _all = all;
      _filterKey = filterKey;
      _cursor.setShown(filterDanmaku(all, options));
    }
    final rate = state.rate > 0 ? state.rate : 1.0;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          // Only the video area, not the bars around it.
          final screen = box.biggest;
          final video = applyBoxFit(
            widget.fit,
            Size(width.toDouble(), height.toDouble()),
            screen,
          ).destination;
          final size = Size(
            min(video.width, screen.width),
            min(video.height, screen.height),
          );
          final option = _option(options, size.height, rate);
          final optionKey = (options, size.height, rate);
          if (_controller != null && optionKey != _optionKey) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _controller?.updateOption(option),
            );
          }
          _optionKey = optionKey;
          return Center(
            child: SizedBox.fromSize(
              size: size,
              child: DanmakuScreen(
                createdController: (controller) {
                  _controller = controller;
                  _cursor.unsync();
                  _syncRunning();
                },
                option: option,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The player settings' Danmaku section, with AoWave's options, ranges and
/// defaults.
class DanmakuSettingsSection extends ConsumerWidget {
  const DanmakuSettingsSection({super.key, required this.picks});

  /// The series' picks, which keep the comment delay.
  final SeriesPicks picks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final o = ref.watch(danmakuOptionsStateProvider);
    final notifier = ref.read(danmakuOptionsStateProvider.notifier);
    String percent(int v) => '$v%';

    /// [control] beside its name, or below it where large text leaves the
    /// two no room on one line.
    Widget named(String label, Widget control, {String? value}) {
      final name = Text(
        label,
        style: tokens.text.row.copyWith(color: tokens.color.fgMuted),
      );
      final figure = value == null
          ? null
          : Text(
              value,
              textAlign: TextAlign.end,
              style: tokens.caption.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            );
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
        child: MediaQuery.textScalerOf(context).scale(10) > 13
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: name),
                      ?figure,
                    ],
                  ),
                  control,
                ],
              )
            : Row(
                children: [
                  SizedBox(width: 96, child: name),
                  Expanded(child: control),
                  if (figure != null) SizedBox(width: 48, child: figure),
                ],
              ),
      );
    }

    Widget slider(
      String label,
      int value,
      int from,
      int to,
      int step,
      void Function(DanmakuOptions o, int v) apply, [
      String Function(int v)? text,
    ]) {
      final figure = (text ?? (v) => '$v')(value);
      return named(
        label,
        Slider(
          value: value.clamp(from, to).toDouble(),
          min: from.toDouble(),
          max: to.toDouble(),
          divisions: (to - from) ~/ step,
          label: figure,
          onChanged: (v) => notifier.set((o) => apply(o, v.round())),
        ),
        value: figure,
      );
    }

    Widget hide(
      String label,
      bool value,
      void Function(DanmakuOptions o, bool v) apply,
    ) => FilterChip(
      label: Text(label),
      selected: value,
      onSelected: (v) => notifier.set((o) => apply(o, v)),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShioriSwitchRow(
            title: l10n.show_danmaku,
            subtitle: l10n.show_danmaku_subtitle,
            value: o.enabled,
            onChanged: (v) => notifier.set((o) => o.enabled = v),
          ),
          ListenableBuilder(
            listenable: picks,
            builder: (context, _) {
              final halves = (picks.commentDelaySecs * 2).round();
              void set(int v) =>
                  picks.commentDelaySecs = v.clamp(-120, 120) / 2;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsStepperRow(
                    label: l10n.danmaku_delay,
                    value: commentDelayLabel(halves / 2),
                    onDecrement: () => set(halves - 1),
                    onIncrement: () => set(halves + 1),
                  ),
                  Slider(
                    value: halves.toDouble(),
                    min: -120,
                    max: 120,
                    divisions: 240,
                    label: commentDelayLabel(halves / 2),
                    onChanged: (v) => set(v.round()),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ShioriSpace.s16,
                    ),
                    child: Text(
                      l10n.danmaku_delay_hint,
                      style: tokens.caption.copyWith(
                        color: tokens.color.fgMuted,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
            child: named(
              l10n.danmaku_outline,
              ShioriSegmentedControl<int>(
                segments: [
                  ShioriSegment(value: 0, label: l10n.danmaku_outline_none),
                  ShioriSegment(value: 1, label: l10n.danmaku_outline_thin),
                  ShioriSegment(value: 2, label: l10n.danmaku_outline_thick),
                ],
                selected: o.outline,
                onSelected: (v) => notifier.set((o) => o.outline = v),
              ),
            ),
          ),
          slider(
            l10n.color_opacity,
            o.opacityPct,
            10,
            100,
            5,
            (o, v) => o.opacityPct = v,
            percent,
          ),
          slider(
            l10n.danmaku_size,
            o.fontScalePct,
            50,
            200,
            10,
            (o, v) => o.fontScalePct = v,
            percent,
          ),
          slider(
            l10n.speed,
            o.speedPct,
            25,
            400,
            25,
            (o, v) => o.speedPct = v,
            percent,
          ),
          slider(
            l10n.danmaku_area,
            o.areaPct,
            10,
            100,
            5,
            (o, v) => o.areaPct = v,
            percent,
          ),
          // No limit, stored as 0, is the most comments: at the right end.
          slider(
            l10n.danmaku_density,
            o.maxOnScreen == 0 ? 210 : o.maxOnScreen,
            10,
            210,
            10,
            (o, v) => o.maxOnScreen = v > 200 ? 0 : v,
            (v) => v > 200 ? l10n.danmaku_no_limit : '$v',
          ),
          slider(
            l10n.danmaku_hide_spam,
            o.minWeight,
            0,
            11,
            1,
            (o, v) => o.minWeight = v,
          ),
          ShioriSwitchRow(
            title: l10n.bold,
            value: o.bold,
            onChanged: (v) => notifier.set((o) => o.bold = v),
          ),
          ShioriSwitchRow(
            title: l10n.danmaku_white,
            value: o.blockColour,
            onChanged: (v) => notifier.set((o) => o.blockColour = v),
          ),
          SettingsSectionLabel(l10n.danmaku_hide_types),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
            child: Wrap(
              spacing: ShioriSpace.s8,
              runSpacing: ShioriSpace.s8,
              children: [
                hide(
                  l10n.danmaku_scrolling,
                  o.blockScroll,
                  (o, v) => o.blockScroll = v,
                ),
                hide(l10n.danmaku_top, o.blockTop, (o, v) => o.blockTop = v),
                hide(
                  l10n.danmaku_bottom,
                  o.blockBottom,
                  (o, v) => o.blockBottom = v,
                ),
                hide(
                  l10n.danmaku_repeats,
                  o.blockRepeat,
                  (o, v) => o.blockRepeat = v,
                ),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
              child: TextButton(
                onPressed: notifier.reset,
                child: Text(l10n.reset),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
