import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/modules/library/tv_home/tv_home_layout.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/reader/next_chapter.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

/// Turns through the first few, and holds while it has focus.
class TvHomeHero extends StatefulWidget {
  const TvHomeHero({super.key, required this.items});
  final List<Manga> items;

  @override
  State<TvHomeHero> createState() => _TvHomeHeroState();
}

class _TvHomeHeroState extends State<TvHomeHero>
    with SingleTickerProviderStateMixin {
  static const _dwell = Duration(seconds: 7);
  int _index = 0;
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    // One clock drives both the dwell timer and the progress indicator.
    _ctrl = AnimationController(vsync: this, duration: _dwell)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed && mounted) {
          setState(() => _index = (_index + 1) % widget.items.length);
          _ctrl.forward(from: 0);
        }
      });
    if (widget.items.length > 1) _ctrl.forward();
  }

  void _setPaused(bool paused) {
    if (widget.items.length <= 1) return;
    if (paused) {
      _ctrl.stop();
    } else if (!_ctrl.isAnimating) {
      _ctrl.forward();
    }
  }

  @override
  void didUpdateWidget(TvHomeHero old) {
    super.didUpdateWidget(old);
    if (_index >= widget.items.length) _index = 0;
    if (widget.items.length > 1 && !_ctrl.isAnimating) _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final manga = widget.items[_index.clamp(0, widget.items.length - 1)];
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: _setPaused,
      child: Stack(
        children: [
          AnimatedSwitcher(
            duration: ShioriMotion.exitSlow,
            child: _HeroContent(key: ValueKey(manga.id), manga: manga),
          ),
          if (widget.items.length > 1)
            Positioned(
              right: 34,
              bottom: 26,
              child: _RotationDots(
                controller: _ctrl,
                count: widget.items.length,
                index: _index,
              ),
            ),
        ],
      ),
    );
  }
}

/// Deliberately not a countdown number.
class _RotationDots extends StatelessWidget {
  const _RotationDots({
    required this.controller,
    required this.count,
    required this.index,
  });
  final AnimationController controller;
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final accent = context.shiori.color.accentInk;
    final muted = Colors.white.withValues(alpha: 0.28);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == index;
        return Padding(
          padding: const EdgeInsetsDirectional.only(start: 6),
          child: active
              ? SizedBox(
                  width: 24,
                  height: 4,
                  child: AnimatedBuilder(
                    animation: controller,
                    builder: (context, _) => ClipRRect(
                      borderRadius: BorderRadius.circular(ShioriShape.badge),
                      child: LinearProgressIndicator(
                        value: controller.value,
                        minHeight: 4,
                        backgroundColor: muted,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                  ),
                )
              : Container(
                  width: 6,
                  height: 4,
                  decoration: BoxDecoration(
                    color: muted,
                    borderRadius: BorderRadius.circular(ShioriShape.badge),
                  ),
                ),
        );
      }),
    );
  }
}

class _HeroContent extends ConsumerWidget {
  const _HeroContent({required this.manga, super.key});
  final Manga manga;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = resolveCoverImage(manga, ref);
    final total = chapterRepository.countByMangaId(manga.id);
    final read = chapterRepository.countReadByMangaId(manga.id);
    final unread = manga.unreadChaptersCount(settingsRepository.current);
    final resume =
        resumeTargetFor(
          manga,
          incognito: ref.watch(incognitoModeStateProvider),
        ) ??
        firstUnreadChapterFor(manga);
    final posMs = int.tryParse(resume?.lastPageRead ?? '') ?? 0;

    // Episodes watched of all: durations aren't reliably stored.
    final progress = (total > 0 && read > 0 && read < total)
        ? read / total
        : 0.0;
    final hasBar = progress > 0;

    final metaBits = <String>[
      if (resume != null) nameOfChapter(resume, manga, context.l10n),
      if (posMs > 0) context.l10n.tv_resume_at(tvFormatMs(posMs)),
      if (unread > 0) context.l10n.tv_new_count(unread),
      if ((manga.source ?? '').isNotEmpty) manga.source!,
    ].where((bit) => bit.isNotEmpty).toList();
    final genreBits = (manga.genre ?? const <String>[])
        .where((g) => g.trim().isNotEmpty)
        .take(3)
        .toList();

    return ClipRect(
      child: SizedBox(
        height: 330,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Its own alpha fades the bottom; the top is faded from outside.
            ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.72, 1.0],
                colors: [Colors.white, Colors.white, Colors.transparent],
              ).createShader(rect),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                    child: Image(image: image, fit: BoxFit.cover),
                  ),
                  // Darken the start so the title/summary stay readable.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        // shiori: scrim under text on artwork, for a television
                        colors: [Color(0xDB000000), Color(0x40000000)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(28, 26, 40, 28),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(ShioriShape.cover),
                    child: AspectRatio(
                      aspectRatio: 0.68,
                      child: Image(image: image, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          manga.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: ShioriType.reference.screenTitle.fontSize,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (metaBits.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            metaBits.join('  ·  '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: ShioriType.reference.row.fontSize,
                            ),
                          ),
                        ],
                        if (genreBits.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            genreBits.join('  ·  '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                              fontSize: ShioriType.reference.meta.fontSize,
                            ),
                          ),
                        ],
                        if (hasBar) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    ShioriShape.badge,
                                  ),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 5,
                                    backgroundColor: Colors.white.withValues(
                                      alpha: Alphas.hairline,
                                    ),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      context.shiori.color.accentInk,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '$read / $total',
                                style: TextStyle(
                                  color: Colors.white.withValues(
                                    alpha: Alphas.secondary,
                                  ),
                                  fontSize: ShioriType.reference.meta.fontSize,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if ((manga.description ?? '').trim().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            manga.description!.trim(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: ShioriType.reference.row.fontSize,
                              height: 1.35,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _HeroContinueButton(manga: manga, chapter: resume),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroContinueButton extends StatefulWidget {
  const _HeroContinueButton({required this.manga, this.chapter});
  final Manga manga;
  final Chapter? chapter;

  @override
  State<_HeroContinueButton> createState() => _HeroContinueButtonState();
}

class _HeroContinueButtonState extends State<_HeroContinueButton> {
  bool _focused = false;

  void _resume() {
    widget.chapter?.pushToReaderView(context, ignoreIsRead: true);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.shiori.color.accentInk;
    return Focus(
      // Entry focus is the "All" pill's: the hero must not steal it.
      autofocus: false,
      onFocusChange: (f) {
        setState(() => _focused = f);
        // Back up from the rows: bring the whole poster into view.
        if (f) {
          Scrollable.maybeOf(context)?.position.animateTo(
            0,
            duration: ShioriMotion.standard,
            curve: Curves.easeOut,
          );
        }
      },
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent && isTvSelectKey(event.logicalKey)) {
          _resume();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: _resume,
        child: AnimatedContainer(
          duration: ShioriMotion.fast,
          curve: Curves.easeOut,
          transform: Matrix4.identity()
            ..scaleByDouble(
              _focused ? 1.05 : 1.0,
              _focused ? 1.05 : 1.0,
              _focused ? 1.05 : 1.0,
              1,
            ),
          transformAlignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ShioriShape.cover),
            color: _focused ? accent : Colors.white.withValues(alpha: 0.14),
            border: Border.all(
              color: _focused ? accent : Colors.white.withValues(alpha: 0.28),
              width: 2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Symbols.play_arrow_rounded,
                fill: 1,
                color: _focused ? ShioriColors.onFill(accent) : Colors.white,
              ),
              const SizedBox(width: 8),
              Text(
                context.l10n.continue_reading,
                style: TextStyle(
                  color: _focused ? ShioriColors.onFill(accent) : Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: ShioriType.reference.body.fontSize,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
