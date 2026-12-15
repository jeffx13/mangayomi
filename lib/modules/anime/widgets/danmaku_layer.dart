import 'dart:async';
import 'dart:math';

import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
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
  });

  final Player player;
  final Chapter episode;
  final BoxFit fit;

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

  void _onPosition(Duration position) {
    final controller = _controller;
    if (controller == null || !_visible) return;
    _cursor.advance(
      position.inMilliseconds / 1000,
      cap: ref.read(danmakuOptionsStateProvider).maxOnScreen,
      onScreen: () =>
          controller.scrollDanmaku.length + controller.staticDanmaku.length,
      clear: controller.clear,
      add: (d) => controller.addDanmaku(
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

  DanmakuOption _option(DanmakuOptions o, double videoHeight, double rate) {
    // AoWave's 48 px at 1080p, kept readable on a phone held upright.
    final base = (videoHeight * 48 / 1080).clamp(14.0, 40.0);
    return DanmakuOption(
      fontSize: base * o.fontScalePct / 100,
      fontWeight: o.bold ? 6 : 3,
      area: o.areaPct / 100,
      duration: 10 * 100 / o.speedPct / rate,
      staticDuration: 5 / rate,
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
    if (!options.enabled || all.isEmpty) {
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
    final state = widget.player.state;
    final rate = state.rate > 0 ? state.rate : 1.0;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          // Only the video area, not the bars around it.
          final screen = box.biggest;
          final video = state.width != null && state.height != null
              ? applyBoxFit(
                  widget.fit,
                  Size(state.width!.toDouble(), state.height!.toDouble()),
                  screen,
                ).destination
              : screen;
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
  const DanmakuSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final o = ref.watch(danmakuOptionsStateProvider);
    final notifier = ref.read(danmakuOptionsStateProvider.notifier);
    String percent(int v) => '$v%';

    Widget named(String label) => SizedBox(
      width: 96,
      child: Text(
        label,
        style: tokens.text.row.copyWith(color: tokens.color.fgMuted),
      ),
    );

    Widget slider(
      String label,
      int value,
      int from,
      int to,
      int step,
      void Function(DanmakuOptions o, int v) apply, [
      String Function(int v)? text,
    ]) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
      child: Row(
        children: [
          named(label),
          Expanded(
            child: Slider(
              value: value.clamp(from, to).toDouble(),
              min: from.toDouble(),
              max: to.toDouble(),
              divisions: (to - from) ~/ step,
              label: (text ?? (v) => '$v')(value),
              onChanged: (v) => notifier.set((o) => apply(o, v.round())),
            ),
          ),
          SizedBox(
            width: 48,
            child: Text(
              (text ?? (v) => '$v')(value),
              textAlign: TextAlign.end,
              style: tokens.caption.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );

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
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s16,
              vertical: ShioriSpace.s8,
            ),
            child: Row(
              children: [
                named(l10n.danmaku_outline),
                Expanded(
                  child: ShioriSegmentedControl<int>(
                    segments: [
                      ShioriSegment(value: 0, label: l10n.danmaku_outline_none),
                      ShioriSegment(value: 1, label: l10n.danmaku_outline_thin),
                      ShioriSegment(
                        value: 2,
                        label: l10n.danmaku_outline_thick,
                      ),
                    ],
                    selected: o.outline,
                    onSelected: (v) => notifier.set((o) => o.outline = v),
                  ),
                ),
              ],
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
          slider(
            l10n.danmaku_density,
            o.maxOnScreen,
            0,
            200,
            10,
            (o, v) => o.maxOnScreen = v,
            (v) => v == 0 ? l10n.off : '$v',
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
                hide(l10n.color, o.blockColour, (o, v) => o.blockColour = v),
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
