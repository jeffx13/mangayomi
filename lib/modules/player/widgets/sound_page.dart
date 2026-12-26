import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/player/utils/file_chapters.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/widgets/mobile_player_controls_layout.dart';
import 'package:mangayomi/modules/player/widgets/play_or_pause_button.dart';
import 'package:mangayomi/modules/player/widgets/player_overlay_surface.dart';
import 'package:mangayomi/modules/player/widgets/player_title.dart';
import 'package:mangayomi/modules/widgets/over_bar.dart';
import 'package:mangayomi/providers/bar_buttons_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/theme_provider.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

/// What a player's controls lay a file of sound out with: their own top, the
/// buttons that move through it, the bar and the subtitles for the cover.
typedef SoundPageBuilder = Widget Function(
  Widget top,
  Widget buttons,
  Widget bar, {
  Widget? captions,
  bool locked,
});

/// The book's text in the cover's place: the row above it, which takes the
/// controls' own, and the text.
typedef SoundText = ({Widget top, Widget area});

/// The page of a file of sound, laid out around [buttons]: the cover, what
/// plays, the timeline of its chapter and the [bar]. Nothing on it hides.
class SoundPage extends ConsumerWidget {
  const SoundPage({
    super.key,
    required this.episode,
    required this.chapters,
    required this.player,
    required this.place,
    required this.top,
    required this.buttons,
    required this.bar,
    required this.onChapters,
    required this.onTitle,
    this.speed,
    this.sleepMark,
    this.captions,
    this.locked = false,
    this.text,
    this.textChanges,
  });

  /// Null while the cover shows; asked again as [textChanges] says.
  final SoundText? Function(bool locked)? text;
  final Listenable? textChanges;

  /// The speed set, whatever a held finger plays at.
  final ValueListenable<double>? speed;

  /// Where in the file the sleep timer stops it, or stood when it was set.
  final Duration? Function()? sleepMark;

  /// Shown over the cover, as they are over a picture.
  final Widget? captions;

  final Chapter episode;

  /// Null, as [player] is, before it has one.
  final ChapterSteps? chapters;
  final Player? player;

  /// Where in the file the listener is, also while it opens.
  final Duration Function() place;
  final Widget top, buttons, bar;

  /// The chapter's name tapped.
  final VoidCallback? onChapters;

  /// The book's name was tapped.
  final VoidCallback? onTitle;

  /// Leaves only what says what plays, in its place, and takes no taps.
  final bool locked;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenableBuilder(
    listenable: textChanges ?? const AlwaysStoppedAnimation(null),
    builder: (context, _) => _page(context, ref, text?.call(locked)),
  );

  Widget _page(BuildContext context, WidgetRef ref, SoundText? read) {
    final manga = episode.manga.value!;
    final cover = resolveCoverImage(manga, ref);
    // Gone for a finger, a screen reader and a keyboard alike.
    Widget unlessLocked(Widget child) => ExcludeFocus(
      excluding: locked,
      child: ExcludeSemantics(
        excluding: locked,
        child: IgnorePointer(
          ignoring: locked,
          child: AnimatedOpacity(
            opacity: locked ? 0 : 1,
            duration: ShioriMotion.of(context, ShioriMotion.standard),
            child: child,
          ),
        ),
      ),
    );
    final art = IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s32,
              vertical: ShioriSpace.s8,
            ),
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(ShioriShape.card),
                child: Image(
                  image: cover,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          ?captions,
        ],
      ),
    );
    final below = [
      if (read == null)
        ClearOfPanel(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s32),
            child: _Words(
              episode: episode,
              chapters: chapters,
              onTap: locked ? null : onChapters,
              onTitle: locked ? null : onTitle,
            ),
          ),
        ),
      const SizedBox(height: ShioriSpace.s12),
      unlessLocked(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s32),
          child: _Timeline(
            episode: episode,
            chapters: chapters,
            player: player,
            place: place,
            speed: speed,
            sleepMark: sleepMark,
            compact: read != null,
          ),
        ),
      ),
      const SizedBox(height: ShioriSpace.s16),
      unlessLocked(buttons),
    ];
    final foot = unlessLocked(
      Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(ShioriSpace.s8),
            child: bar,
          ),
        ),
      ),
    );
    final shown = read == null ? art : read.area;
    final insets = MediaQuery.viewPaddingOf(context);
    final page = Stack(
      fit: StackFit.expand,
      children: [
        _Backdrop(cover),
        // Nothing but its parts takes a tap: the video's gestures are below.
        Padding(
          padding: EdgeInsets.only(bottom: insets.bottom),
          child: LayoutBuilder(
            builder: (context, box) => Column(
              children: [
                // Its words stay while locked, as the cover page's do.
                if (read == null) unlessLocked(top) else read.top,
                if (box.maxWidth > box.maxHeight)
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: shown),
                        Expanded(
                          child: _Shrinking(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ...below,
                                const SizedBox(height: ShioriSpace.s8),
                                foot,
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Expanded(child: shown),
                  Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: below,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: read == null ? ShioriSpace.s24 : ShioriSpace.s8,
                  ),
                  foot,
                ],
              ],
            ),
          ),
        ),
      ],
    );
    // Dark in either theme, as the controls over a video are, and so are the
    // clock and battery light.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Theme(data: ref.watch(darkThemeProvider), child: page),
    );
  }
}

/// The page of a file of sound whose player is on its way: all of it that does
/// not need one stands in its place already.
class SoundPageOpening extends ConsumerWidget {
  const SoundPageOpening({
    super.key,
    required this.episode,
    required this.place,
    required this.onBack,
  });

  final Chapter episode;
  final Duration place;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Material(
    color: Colors.black,
    child: SoundPage(
      episode: episode,
      chapters: null,
      player: null,
      place: () => place,
      onChapters: null,
      onTitle: null,
      top: MobilePlayerTopSafeArea(
        isDesktop: isDesktop,
        child: Row(
          children: [
            ShioriOverlayIconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              size: 24,
              onPressed: onBack,
              icon: const BackButtonIcon(),
            ),
          ],
        ),
      ),
      buttons: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Visibility.maintain(
              visible: false,
              child: ShioriOverlayIconButton(
                tooltip: context.l10n.play,
                emphasized: true,
                size: playButtonSize,
                onPressed: null,
                icon: const Icon(Symbols.play_arrow_rounded),
              ),
            ),
            const PlayerBuffering(),
          ],
        ),
      ),
      bar: SizedBox(
        height: ShioriActionBar.heightOf(
          context,
          names: ref.watch(barNamesProvider),
        ),
      ),
    ),
  );
}

/// Smaller rather than cut off, where a phone on its side has no room.
class _Shrinking extends StatelessWidget {
  const _Shrinking({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(width: box.maxWidth, child: child),
      ),
    ),
  );
}

/// The cover's colors, dimmed, behind the whole page.
class _Backdrop extends StatelessWidget {
  const _Backdrop(this.cover);

  final ImageProvider cover;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: coverColors(cover),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          const ColoredBox(color: ShioriScrim.panel),
        ],
      ),
    ),
  );
}

/// The chapter playing, or else the file, and the book with where in it.
class _Words extends StatelessWidget {
  const _Words({
    required this.episode,
    required this.chapters,
    required this.onTap,
    required this.onTitle,
  });

  final Chapter episode;
  final ChapterSteps? chapters;
  final VoidCallback? onTap;
  final VoidCallback? onTitle;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([chapters?.changes]),
    builder: (context, _) {
      final l10n = context.l10n;
      final text = context.shiori.text;
      final steps = chapters;
      final chapter = steps?.name(l10n);
      final book = episode.manga.value?.name ?? '';
      final name = Text(
        chapter ?? nameOfChapter(episode, episode.manga.value, l10n),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: text.seriesTitle.copyWith(color: Colors.white),
      );
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (chapter == null || onTap == null)
              name
            else
              Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTap,
                  child: name,
                ),
              ),
            PlayerTitle(
              onTap: onTitle,
              child: Text(
                steps == null || chapter == null
                    ? book
                    : '$book · ${l10n.sound_chapter_of(steps.current.value! + 1, steps.chapters.length)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.body.copyWith(
                  color: Colors.white.withValues(alpha: Alphas.secondary),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// The slider over the chapter playing, or over the file without chapters,
/// and the time left of the whole at the playing speed.
class _Timeline extends ConsumerStatefulWidget {
  const _Timeline({
    required this.episode,
    required this.chapters,
    required this.player,
    required this.place,
    required this.speed,
    required this.sleepMark,
    required this.compact,
  });

  final Chapter episode;
  final ChapterSteps? chapters;
  final Player? player;
  final Duration Function() place;
  final ValueListenable<double>? speed;
  final Duration? Function()? sleepMark;

  /// One row, the times beside the slider, where the text needs the room.
  final bool compact;

  @override
  ConsumerState<_Timeline> createState() => _TimelineState();
}

class _TimelineState extends ConsumerState<_Timeline> {
  /// Where the thumb is dragged to.
  Duration? _dragged;

  /// The chapter dragged through: playing on into the next must not move it
  /// from under the finger.
  (Duration, Duration)? _held;

  /// Whether this file is a part of a book in several, and how long those
  /// after it last; null while that is not known. Worked out once a file, not
  /// at every tick.
  late (bool, Duration?) _rest = _restOfBook();

  @override
  void didUpdateWidget(_Timeline old) {
    super.didUpdateWidget(old);
    if (old.episode.id != widget.episode.id) _rest = _restOfBook();
  }

  (bool, Duration?) _restOfBook() {
    final book = widget.episode.manga.value;
    final files = book?.chaptersInOrder() ?? const <Chapter>[];
    final at = files.indexWhere((c) => c.id == widget.episode.id);
    // A book of this device in one file is that file.
    if (at < 0 || files.length < 2 && book?.isLocalArchive != true) {
      return (false, null);
    }
    return (true, totalLength(files.skip(at + 1)));
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.player;
    if (player == null) return _bar(context, Duration.zero);
    // The chapters can arrive while nothing plays.
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.chapters?.changes,
        widget.speed,
        playerSleep,
      ]),
      builder: (context, _) => StreamBuilder<Duration>(
        stream: player.stream.position,
        builder: (context, _) => _bar(context, player.state.duration),
      ),
    );
  }

  /// [opened] is the file's length as the player says it, once it has it open.
  Widget _bar(BuildContext context, Duration opened) {
    final l10n = context.l10n;
    final whole = opened > Duration.zero
        ? opened
        : totalLength([widget.episode]) ?? Duration.zero;
    final place = widget.place();
    final at = _dragged ?? place;
    final span =
        _held ??
        widget.chapters?.spanAt(place, whole) ??
        (Duration.zero, whole);
    final (start, end) = span;
    final length = end > start ? end - start : Duration.zero;
    final into = _within(at - start, length);
    final rate = widget.speed?.value ?? 1.0;
    final rest = _within(whole - at, whole);
    String time(Duration of) => listeningTime(l10n, of * (1 / rate));
    final (parts, after) = _rest;
    final left = whole <= Duration.zero
        ? ''
        : !parts
        ? l10n.audio_time_left(time(rest))
        : after == null
        ? l10n.sound_left_in_file(time(rest))
        : l10n.sound_left_in_book(time(rest + after));
    final style = context.shiori.text.meta.copyWith(
      color: Colors.white.withValues(alpha: Alphas.secondary),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    void seek(Duration to) => widget.player?.seek(start + to);
    Duration stepped(int seconds) =>
        _within(into + Duration(seconds: seconds), length);
    final max = length.inMilliseconds.toDouble();
    final skip = ref.watch(defaultDoubleTapToSkipLengthStateProvider);
    final moon = switch (widget.sleepMark?.call()) {
      final mark? when max > 0 && mark >= start && mark <= end =>
        (mark - start).inMilliseconds / max,
      _ => null,
    };
    final slider = Semantics(
      slider: true,
      label: l10n.sound_position,
      value: '${clockTime(into)} / ${clockTime(length)}',
      increasedValue: clockTime(stepped(skip)),
      decreasedValue: clockTime(stepped(-skip)),
      onIncrease: () => seek(stepped(skip)),
      onDecrease: () => seek(stepped(-skip)),
      excludeSemantics: true,
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: ShioriSpace.s4,
          padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s12),
          activeTrackColor: Colors.white,
          inactiveTrackColor: Colors.white.withValues(alpha: Alphas.accentTint),
          thumbColor: Colors.white,
          // Still while the file opens, it looks as it will.
          disabledActiveTrackColor: Colors.white,
          disabledInactiveTrackColor: Colors.white.withValues(
            alpha: Alphas.accentTint,
          ),
          disabledThumbColor: Colors.white,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
          trackShape: _TimelineTrack(
            moon: moon,
            ground: context.shiori.color.ink0,
          ),
        ),
        child: Slider(
          max: max <= 0 ? 1 : max,
          value: into.inMilliseconds.toDouble(),
          onChangeStart: (_) => _held = span,
          onChanged: opened <= Duration.zero
              ? null
              : (value) => setState(
                  () =>
                      _dragged = start + Duration(milliseconds: value.round()),
                ),
          onChangeEnd: (value) {
            seek(Duration(milliseconds: value.round()));
            setState(() => _dragged = _held = null);
          },
        ),
      ),
    );
    final passed = Text(clockTime(into), style: style);
    final toCome = Text('−${clockTime(length - into)}', style: style);
    return Directionality(
      // Time runs from left to right in every language.
      textDirection: TextDirection.ltr,
      child: widget.compact
          ? Row(
              spacing: ShioriSpace.s12,
              children: [
                passed,
                Expanded(child: slider),
                toCome,
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                slider,
                Row(
                  children: [
                    passed,
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ShioriSpace.s8,
                        ),
                        // An empty line is higher than one with words in it.
                        child: left.isEmpty
                            ? null
                            : Text(
                                left,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                textDirection: Directionality.of(this.context),
                                style: style,
                              ),
                      ),
                    ),
                    toCome,
                  ],
                ),
              ],
            ),
    );
  }

  static Duration _within(Duration time, Duration length) =>
      time < Duration.zero
      ? Duration.zero
      : time > length
      ? length
      : time;
}

/// The timeline with a small moon on it, under the thumb: where the sleep timer
/// will stop the book, or where it was set the night before.
class _TimelineTrack extends RoundedRectSliderTrackShape {
  const _TimelineTrack({required this.moon, required this.ground});

  /// From 0 to 1; null for none.
  final double? moon;

  /// Keeps the moon off the line it lies on.
  final Color ground;

  static const _size = 16.0;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 0,
  }) {
    super.paint(
      context,
      offset,
      parentBox: parentBox,
      sliderTheme: sliderTheme,
      enableAnimation: enableAnimation,
      textDirection: textDirection,
      thumbCenter: thumbCenter,
      secondaryOffset: secondaryOffset,
      isDiscrete: isDiscrete,
      isEnabled: isEnabled,
      additionalActiveTrackHeight: 0,
    );
    final moon = this.moon;
    if (moon == null) return;
    final track = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final center = Offset(track.left + track.width * moon, track.center.dy);
    const icon = Symbols.bedtime_rounded;
    final glyph = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: _size,
          color: sliderTheme.thumbColor,
          fontVariations: const [FontVariation('FILL', 1)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    context.canvas.drawCircle(center, _size * 0.6, Paint()..color = ground);
    glyph.paint(
      context.canvas,
      center - Offset(glyph.width / 2, glyph.height / 2),
    );
    glyph.dispose();
  }
}
