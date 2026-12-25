import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/widgets/book_chapters.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:mangayomi/modules/player/widgets/speed_slider.dart';
import 'package:mangayomi/modules/player/utils/temporary_playback_speed.dart';
import 'package:mangayomi/modules/player/utils/track_list_builder.dart';
import 'package:mangayomi/modules/player/widgets/tv_player_focusable.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_decoder_state_provider.dart';
import 'package:mangayomi/modules/player/widgets/player_settings_sections.dart';
import 'package:mangayomi/modules/widgets/sleep_panel.dart';
import 'package:mangayomi/utils/sleep_timer.dart';
import 'package:mangayomi/utils/speed_text.dart';

/// The panel docked beside the TV's video, one category's page at a time.
class TvPlayerSettingsPanel extends ConsumerStatefulWidget {
  const TvPlayerSettingsPanel({
    super.key,
    required this.player,
    required this.speedListenable,
    required this.onSetSpeed,
    required this.selectedShaderListenable,
    required this.qualityOptions,
    required this.subtitleOptions,
    required this.audioOptions,
    required this.headerFocusNode,
    required this.onExitLeft,
    required this.onClose,
    required this.mpvConfig,
    required this.chapterMarks,
    required this.currentChapterMark,
    required this.onSeek,
    required this.sleepStops,
    required this.onSleep,
    this.sound = false,
    this.files,
  });

  /// Whether what plays is a file of sound, which has less to set.
  final bool sound;

  /// The list of a title of sound, in place of a video's chapters.
  final Widget Function(ChapterRow row, VoidCallback onDone)? files;

  final ValueListenable<List<(String, int)>> chapterMarks;
  final ValueListenable<int?> currentChapterMark;
  final ValueChanged<Duration> onSeek;
  final List<SleepStop> Function() sleepStops;
  final ValueChanged<Sleep?> onSleep;

  /// Whether mpv's own scripts run, which the shaders and statistics need.
  final bool mpvConfig;

  final Player player;
  final ValueListenable<double> speedListenable;
  final ValueChanged<double> onSetSpeed;
  final ValueListenable<String> selectedShaderListenable;
  final List<TrackOption> Function() qualityOptions;
  final List<TrackOption> Function() subtitleOptions;
  final List<TrackOption> Function() audioOptions;
  // The player's, to focus on each opening: autofocus fires once.
  final FocusNode headerFocusNode;
  // Left goes to the video: directional focus across the split got lost.
  final VoidCallback onExitLeft;
  final VoidCallback onClose;

  @override
  ConsumerState<TvPlayerSettingsPanel> createState() =>
      _TvPlayerSettingsPanelState();
}

class _TvPlayerSettingsPanelState extends ConsumerState<TvPlayerSettingsPanel> {
  static List<(String, String)> _decoders(AppLocalizations l10n) => [
    ('auto', l10n.decoder_auto_hardware),
    ('auto-copy', 'Auto-copy'),
    ('mediacodec', 'MediaCodec — HW (Android)'),
    ('mediacodec-copy', 'MediaCodec — HW+ (Android)'),
    ('videotoolbox', 'VideoToolbox (Apple)'),
    ('videotoolbox-copy', 'VideoToolbox-copy (Apple)'),
    ('d3d11va', 'D3D11VA (Windows)'),
    ('nvdec', 'NVDEC (CUDA)'),
    ('no', l10n.decoder_software),
  ];

  // null = the category list; otherwise the open category's key.
  String? _open;

  /// The category that was open before, whose row has the focus again.
  String? _before;

  NativePlayer get _native => widget.player.platform as NativePlayer;

  void _drill(String? key) {
    // A row takes the focus by itself only where nothing has it, and without
    // this the header would get it back.
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _before = _open;
      _open = key;
    });
  }

  bool _handleBack() {
    if (_open != null) {
      _drill(null);
      return true;
    }
    widget.onClose();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.shiori.color.accentInk;
    final size = MediaQuery.of(context).size;
    final width = (size.width * 0.26).clamp(300.0, 380.0);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      // Before directional traversal, which loses the focus across the split.
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (node, event) {
          if ((event is KeyDownEvent || event is KeyRepeatEvent) &&
              event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            widget.onExitLeft();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: FocusTraversalGroup(
          child: Container(
            width: width,
            color: context.shiori.color.ink0,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(context),
                  const Divider(height: 1),
                  Expanded(
                    child: _open == null
                        ? _categoryList(context, accent)
                        : _page(context, accent, _open!),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final title = _titleFor(context, _open);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(6, 8, 8, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            focusNode: widget.headerFocusNode,
            onPressed: _handleBack,
            icon: Icon(
              fill: 1,
              _open == null
                  ? Symbols.close_rounded
                  : Symbols.arrow_back_rounded,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: ShioriType.reference.seriesTitle.fontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _titleFor(BuildContext context, String? key) {
    final l10n = context.l10n;
    return switch (key) {
      'playback' => l10n.playback_speed,
      'quality' => l10n.video_quality,
      'subtitles' => l10n.group_subtitles,
      'audio' => widget.sound ? l10n.audio_track : l10n.video_audio,
      'sleep' => l10n.book_sleep_timer,
      'chapters' => l10n.chapters,
      'shaders' => l10n.shaders,
      'decoder' => l10n.hwdec,
      'stats' => l10n.statistics,
      _ => l10n.settings,
    };
  }

  Widget _categoryList(BuildContext context, Color accent) {
    final sound = widget.sound;
    return ValueListenableBuilder(
      valueListenable: widget.chapterMarks,
      builder: (context, marks, _) {
        final entries = [
          if (sound || marks.isNotEmpty) ('chapters', Symbols.list_rounded),
          ('playback', Symbols.speed_rounded),
          ('sleep', Symbols.bedtime_rounded),
          if (!sound || widget.qualityOptions().length > 1)
            ('quality', Symbols.high_quality_rounded),
          if (!sound) ('subtitles', Symbols.subtitles_rounded),
          // The one track and none.
          if (!sound || widget.audioOptions().length > 2)
            ('audio', Symbols.audiotrack_rounded),
          if (!sound && widget.mpvConfig)
            ('shaders', Symbols.auto_awesome_rounded),
          if (!sound) ('decoder', Symbols.memory_rounded),
          if (!sound && widget.mpvConfig) ('stats', Symbols.insights_rounded),
        ];
        return ListView(
          children: [
            for (final e in entries)
              _NavRow(
                accent: accent,
                autofocus: e.$1 == _before,
                icon: e.$2,
                label: _titleFor(context, e.$1),
                trailing: const Icon(
                  Symbols.chevron_right_rounded,
                  fill: 1,
                  size: 20,
                ),
                onTap: () => _drill(e.$1),
              ),
          ],
        );
      },
    );
  }

  Widget _page(BuildContext context, Color accent, String key) {
    switch (key) {
      case 'sleep':
        return ValueListenableBuilder<Sleep?>(
          valueListenable: playerSleep,
          builder: (context, set, _) {
            final l10n = context.l10n;
            final choices = sleepChoices(
              l10n,
              widget.sleepStops(),
              sound: widget.sound,
            );
            return ListView(
              children: [
                for (final (i, (name, choice)) in choices.indexed)
                  _OptionRow(
                    accent: accent,
                    autofocus: i == 0,
                    label: name,
                    hint: choice != null && isSleepSet(choice, set)
                        ? switch (set?.left) {
                            final left? => countdown(l10n, left),
                            null => null,
                          }
                        : null,
                    selected: isSleepSet(choice, set),
                    onTap: () => widget.onSleep(choice),
                  ),
              ],
            );
          },
        );
      case 'chapters':
        Widget row({
          required String label,
          String? hint,
          String? detail,
          bool faint = false,
          required bool selected,
          required bool under,
          required VoidCallback onTap,
        }) => _OptionRow(
          accent: accent,
          autofocus: selected,
          label: label,
          hint: hint,
          detail: detail,
          faint: faint,
          under: under,
          selected: selected,
          onTap: onTap,
        );
        if (widget.files case final files?) return files(row, widget.onClose);
        return ValueListenableBuilder<int?>(
          valueListenable: widget.currentChapterMark,
          builder: (context, current, _) => ListView(
            children: [
              for (final (i, (name, ms)) in widget.chapterMarks.value.indexed)
                row(
                  label: name,
                  hint: clockTime(Duration(milliseconds: ms)),
                  selected: current == i,
                  under: false,
                  onTap: () => widget.onSeek(Duration(milliseconds: ms)),
                ),
            ],
          ),
        );
      case 'playback':
        return ValueListenableBuilder<double>(
          valueListenable: widget.speedListenable,
          builder: (context, rate, _) => ListView(
            children: [
              for (final (i, s) in speedChoices(rate).indexed)
                _OptionRow(
                  accent: accent,
                  autofocus: i == 0,
                  label: speedText(s),
                  selected: (s - rate).abs() < 0.001,
                  onTap: () => widget.onSetSpeed(s),
                ),
              SpeedSlider(speed: rate, onSelect: widget.onSetSpeed),
            ],
          ),
        );
      case 'quality':
        return _trackList(accent, widget.qualityOptions);
      case 'subtitles':
        return _trackList(accent, widget.subtitleOptions);
      case 'audio':
        return _trackList(accent, widget.audioOptions);
      case 'shaders':
        return ValueListenableBuilder<String>(
          valueListenable: widget.selectedShaderListenable,
          builder: (context, current, _) => ListView(
            children: [
              for (final (i, sh) in [
                ...ShadersSectionWidget.shaderModes,
                (context.l10n.off, 'clear_anime'),
              ].indexed)
                _OptionRow(
                  accent: accent,
                  autofocus: i == 0,
                  label: sh.$1,
                  selected: current == sh.$1,
                  onTap: () => _native.command(['script-message', sh.$2]),
                ),
            ],
          ),
        );
      case 'decoder':
        final currentHwdec = ref.watch(hwdecModeStateProvider());
        // Another system's decoder gives software decoding, unsaid.
        final here = _decoders(context.l10n)
            .where((d) => hwdecRunsHere(d.$1) || d.$1 == currentHwdec);
        return ListView(
          children: [
            for (final (i, d) in here.indexed)
              _OptionRow(
                accent: accent,
                autofocus: i == 0,
                label: d.$2,
                selected: currentHwdec == d.$1,
                onTap: () {
                  ref.read(hwdecModeStateProvider().notifier).set(d.$1);
                  // Live-switch mpv too, so it takes effect without a restart.
                  _native.setProperty('hwdec', d.$1);
                },
              ),
          ],
        );
      case 'stats':
        return ListView(
          children: [
            for (var page = 0; page <= StatsSectionWidget.statsPages; page++)
              _NavRow(
                accent: accent,
                autofocus: page == 0,
                icon: Symbols.insights_rounded,
                label: page == 0
                    ? context.l10n.stats_toggle
                    : context.l10n.stats_page(page),
                onTap: () => _native.command([
                  'script-binding',
                  page == 0
                      ? 'stats/display-stats-toggle'
                      : 'stats/display-page-$page',
                ]),
              ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _trackList(Color accent, List<TrackOption> Function() optionsBuilder) {
    // A switched track reaches the player later, so the check follows it.
    return StreamBuilder<Track>(
      stream: widget.player.stream.track,
      builder: (context, _) {
        final options = optionsBuilder();
        if (options.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                context.l10n.no_result,
                style: TextStyle(color: context.shiori.color.fgMuted),
              ),
            ),
          );
        }
        return ListView(
          children: [
            for (final (i, o) in options.indexed)
              _OptionRow(
                accent: accent,
                autofocus: i == 0,
                label: o.label,
                selected: o.selected,
                onTap: o.onTap,
              ),
          ],
        );
      },
    );
  }
}

/// A focusable navigation row (drills in or fires an action).
class _NavRow extends StatefulWidget {
  const _NavRow({
    required this.accent,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.autofocus = false,
  });
  final Color accent;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool autofocus;

  @override
  State<_NavRow> createState() => _NavRowState();
}

class _NavRowState extends State<_NavRow> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: widget.autofocus,
      onFocusChange: (f) => setState(() => _focused = f),
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent && isTvPlayerSelectKey(event.logicalKey)) {
          widget.onTap();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: _focused ? widget.accent.withValues(alpha: 0.18) : null,
            borderRadius: BorderRadius.circular(ShioriShape.card),
          ),
          child: Row(
            children: [
              Icon(widget.icon, size: 20, color: widget.accent),
              const SizedBox(width: 14),
              Expanded(
                child: Text(widget.label, style: context.shiori.text.body),
              ),
              if (widget.trailing != null) widget.trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

/// A focusable selectable option (a check marks the current one).
class _OptionRow extends StatefulWidget {
  const _OptionRow({
    required this.accent,
    required this.label,
    required this.selected,
    required this.onTap,
    this.autofocus = false,
    this.hint,
    this.under = false,
    this.detail,
    this.faint = false,
  });
  final Color accent;
  final String label;
  final String? hint;

  /// Under another row, as a file's chapters are.
  final bool under;
  final String? detail;
  final bool faint;
  final bool selected;
  final VoidCallback onTap;
  final bool autofocus;

  @override
  State<_OptionRow> createState() => _OptionRowState();
}

class _OptionRowState extends State<_OptionRow> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: widget.autofocus,
      onFocusChange: (f) => setState(() => _focused = f),
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent && isTvPlayerSelectKey(event.logicalKey)) {
          widget.onTap();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          padding: EdgeInsetsDirectional.only(
            start: widget.under ? 30 : 14,
            end: 14,
            top: 12,
            bottom: 12,
          ),
          decoration: BoxDecoration(
            color: _focused ? widget.accent.withValues(alpha: 0.18) : null,
            borderRadius: BorderRadius.circular(ShioriShape.card),
          ),
          child: Row(
            spacing: ShioriSpace.s8,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: ShioriType.reference.body.fontSize,
                        fontWeight: widget.selected
                            ? FontWeight.w700
                            : FontWeight.normal,
                        color: widget.faint
                            ? context.shiori.color.fgMuted
                            : null,
                      ),
                    ),
                    if (widget.detail case final detail?)
                      Text(detail, style: context.shiori.caption),
                  ],
                ),
              ),
              if (widget.hint case final hint?)
                Text(hint, style: context.shiori.caption),
              SizedBox.square(
                dimension: 20,
                child: widget.selected
                    ? Icon(
                        Symbols.check_rounded,
                        fill: 1,
                        size: 20,
                        color: widget.accent,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The docked video as one focus stop; Select plays or pauses.
class TvVideoFocusFrame extends StatefulWidget {
  const TvVideoFocusFrame({
    super.key,
    required this.accent,
    required this.player,
    required this.focusNode,
    required this.onSelect,
    required this.onExitRight,
    required this.child,
  });
  final Color accent;
  final Player player;
  final FocusNode focusNode;
  final VoidCallback onSelect;
  final VoidCallback onExitRight;
  final Widget child;

  @override
  State<TvVideoFocusFrame> createState() => _TvVideoFocusFrameState();
}

class _TvVideoFocusFrameState extends State<TvVideoFocusFrame> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: widget.focusNode,
      onFocusChange: (f) => setState(() => _focused = f),
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent || event is KeyRepeatEvent) {
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            widget.onExitRight();
            return KeyEventResult.handled;
          }
        }
        if (event is KeyDownEvent && isTvPlayerSelectKey(event.logicalKey)) {
          widget.onSelect();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: AnimatedContainer(
        duration: ShioriMotion.fast,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ShioriShape.card),
          border: Border.all(
            color: _focused ? widget.accent : Colors.transparent,
            width: 3,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(ShioriShape.card),
          child: Stack(
            fit: StackFit.expand,
            children: [
              widget.child,
              if (_focused)
                Center(
                  child: StreamBuilder<bool>(
                    stream: widget.player.stream.playing,
                    initialData: widget.player.state.playing,
                    builder: (context, snap) {
                      final playing = snap.data ?? true;
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Icon(
                            fill: 1,
                            playing
                                ? Symbols.pause_rounded
                                : Symbols.play_arrow_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
