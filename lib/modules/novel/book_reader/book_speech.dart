import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/modules/novel/tts/speech_rules_page.dart';
import 'package:mangayomi/modules/novel/tts/tts_settings_tab.dart';
import 'package:mangayomi/modules/novel/tts/voices.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The sleep timer value for stopping at the end of the chapter; other
/// values are minutes, and 0 is off.
const sleepAtChapterEnd = -1;

/// The speeds the bar's button steps through.
const _speeds = [0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0];

/// Read aloud's controls, in the book's [colors]: how far the voice is, or
/// the way back to it, then the speed, ⏮ ⏯ ⏭, the sleep timer, the voice and
/// Stop in one row.
class ReadAloudBar extends ConsumerWidget {
  const ReadAloudBar({
    super.key,
    required this.colors,
    required this.away,
    required this.onFollow,
    required this.sleep,
    required this.onSleep,
    required this.language,
  });

  final BookTheme colors;

  /// Whether the page was turned away from the voice, and what brings it back.
  final bool away;
  final VoidCallback onFollow;

  /// Minutes left, 0 or [sleepAtChapterEnd].
  final int sleep;
  final void Function(int) onSleep;

  /// The language being read, whose voices the voice sheet lists.
  final String language;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tts = NovelTtsService.instance;
    final speed = ref.watch(ttsSpeechRateStateProvider);
    final small = context.shiori.text.meta.copyWith(color: colors.faint);
    Widget button(String tooltip, Widget icon, VoidCallback onPressed) =>
        Expanded(
          child: IconButton(
            tooltip: tooltip,
            constraints: const BoxConstraints(minHeight: 48, minWidth: 40),
            padding: EdgeInsets.zero,
            onPressed: onPressed,
            icon: icon,
          ),
        );
    Widget words(String text) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: context.shiori.text.meta.copyWith(
          color: colors.fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Material(
            color: Color.alphaBlend(
              colors.fg.withValues(alpha: 0.08),
              colors.bg,
            ),
            elevation: 2,
            borderRadius: BorderRadius.circular(ShioriShape.card),
            clipBehavior: Clip.antiAlias,
            child: IconTheme(
              data: IconThemeData(color: colors.fg, size: 24),
              child: ListenableBuilder(
                listenable: tts,
                builder: (context, _) {
                  final playing = tts.state == TtsState.playing;
                  final total = tts.paragraphs.length;
                  final at = tts.currentIndex + 1;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LinearProgressIndicator(
                        value: total == 0 ? 0 : at / total,
                        minHeight: 3,
                        color: colors.link,
                        backgroundColor: colors.fg.withValues(alpha: 0.12),
                      ),
                      InkWell(
                        onTap: away ? onFollow : null,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: 28,
                            minWidth: double.infinity,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                            child: Center(
                              heightFactor: 1,
                              child: away
                                  ? Text.rich(
                                      TextSpan(
                                        children: [
                                          WidgetSpan(
                                            alignment:
                                                PlaceholderAlignment.middle,
                                            child: Icon(
                                              Symbols.my_location_rounded,
                                              size: 16,
                                              color: colors.link,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ' ${l10n.tts_back_to_voice}',
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                      style: small.copyWith(
                                        color: colors.link,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )
                                  : Text(
                                      l10n.tts_paragraph_progress(
                                        '$at',
                                        '$total',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: small,
                                    ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          children: [
                            button(
                              '${l10n.tts_speed}: ${speedLabel(speed)}',
                              words(speedLabel(speed)),
                              () {
                                final next = _speeds.firstWhere(
                                  (s) => s > speed + 0.01,
                                  orElse: () => _speeds.first,
                                );
                                ref
                                    .read(ttsSpeechRateStateProvider.notifier)
                                    .set(next);
                                tts.setSpeed(next);
                              },
                            ),
                            button(
                              l10n.tts_previous,
                              const Icon(
                                Symbols.skip_previous_rounded,
                                fill: 1,
                              ),
                              () {
                                onFollow();
                                unawaited(tts.skipPrevious());
                              },
                            ),
                            button(
                              playing ? l10n.tts_pause : l10n.tts_play,
                              Icon(
                                playing
                                    ? Symbols.pause_rounded
                                    : Symbols.play_arrow_rounded,
                                fill: 1,
                                size: 32,
                                color: colors.link,
                              ),
                              () {
                                if (!playing) onFollow();
                                unawaited(tts.toggle());
                              },
                            ),
                            button(
                              l10n.tts_next,
                              const Icon(Symbols.skip_next_rounded, fill: 1),
                              () {
                                onFollow();
                                unawaited(tts.skipNext());
                              },
                            ),
                            Expanded(child: _sleepButton(context, words)),
                            button(
                              l10n.book_voice,
                              const Icon(Symbols.record_voice_over_rounded),
                              () => showVoicePicker(context, language),
                            ),
                            button(
                              l10n.tts_stop,
                              const Icon(Symbols.close_rounded),
                              () => unawaited(tts.stop()),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sleepButton(BuildContext context, Widget Function(String) words) {
    final l10n = context.l10n;
    return PopupMenuButton<int>(
      tooltip: switch (sleep) {
        0 => l10n.book_sleep_timer,
        sleepAtChapterEnd =>
          '${l10n.book_sleep_timer}: ${l10n.book_sleep_chapter_end}',
        _ => '${l10n.book_sleep_timer}: ${l10n.book_sleep_in(sleep)}',
      },
      initialValue: sleep,
      onSelected: onSleep,
      itemBuilder: (context) => [
        PopupMenuItem(value: 0, child: Text(l10n.book_sleep_off)),
        for (final m in const [5, 10, 15, 30, 45, 60])
          PopupMenuItem(value: m, child: Text(l10n.book_sleep_in(m))),
        PopupMenuItem(
          value: sleepAtChapterEnd,
          child: Text(l10n.book_sleep_chapter_end),
        ),
      ],
      child: SizedBox(
        height: 48,
        child: Center(
          child: sleep > 0
              ? words(l10n.book_sleep_in(sleep))
              : Icon(
                  Symbols.bedtime_rounded,
                  fill: sleep == 0 ? 0 : 1,
                  color: sleep == 0 ? null : colors.link,
                ),
        ),
      ),
    );
  }
}

/// Shows read aloud's settings and the voices for [language], to choose one
/// or leave it to the best installed, kept for that language.
void showVoicePicker(BuildContext context, String language) {
  final key = voiceKey(language);
  final want = speechLocale(language).toLowerCase();
  final voices = NovelTtsService.instance.getVoices().then((list) {
    final ours = [
      for (final v in list)
        if (voiceKey(v['locale'] ?? '') == key ||
            // Cantonese can read any Chinese text, if asked to.
            want.startsWith('zh') && voiceKey(v['locale'] ?? '') == 'yue')
          v,
    ];
    int rank(Voice v) => switch (v['quality']) {
      _ when voiceKey(v['locale'] ?? '') != key => 4,
      'premium' => 0,
      'enhanced' => 1,
      // The sound effects of old macOS (Bells, Boing) come last.
      _ => '${v['identifier']}'.contains('speech.synthesis.voice.') ? 3 : 2,
    };
    int region(Voice v) =>
        speechLocale(v['locale'] ?? '').toLowerCase() == want ? 0 : 1;
    return ours..sort((a, b) {
      for (final order in [
        rank(a) - rank(b),
        region(a) - region(b),
        '${a['name']}'.compareTo('${b['name']}'),
      ]) {
        if (order != 0) return order;
      }
      return 0;
    });
  });
  unawaited(
    showShioriSheet<void>(
      context,
      title: context.l10n.book_voice,
      maxHeightFactor: 0.8,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final l10n = context.l10n;
          final chosen = ref.watch(bookReaderOptionsProvider).voices[key];
          void choose(Voice? v) =>
              ref.read(bookReaderOptionsProvider.notifier).set((o) {
                final voices = {...o.voices}..remove(key);
                if (v != null) {
                  voices[key] = {
                    'name': ?v['name'],
                    'locale': ?v['locale'],
                    'identifier': ?v['identifier'],
                  };
                }
                o.voices = voices;
              });
          String about(Voice v) => [
            languageLabel(v['locale'] ?? ''),
            if (v['quality'] == 'premium') l10n.book_voice_premium,
            if (v['quality'] == 'enhanced') l10n.book_voice_enhanced,
          ].join(' · ');
          return FutureBuilder<List<Voice>>(
            future: voices,
            builder: (context, result) {
              final list = result.data ?? const <Voice>[];
              final best = bestVoice(list, want);
              final kept =
                  chosen != null && list.any((v) => sameVoice(v, chosen));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const TtsSettingsTab(inReader: true),
                  ShioriSettingRow(
                    icon: Symbols.spellcheck_rounded,
                    title: l10n.speech_rules,
                    onTap: () => unawaited(showSpeechRules(context)),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    // Every region's voices are under it.
                    child: ShioriGroupLabel(
                      languageLabel(language).split(' (').first,
                    ),
                  ),
                  ShioriSettingRow(
                    title: l10n.tts_voice_automatic,
                    subtitle: best == null
                        ? l10n.tts_voice_system
                        : '${best['name']} · ${about(best)}',
                    trailing: kept ? null : const Icon(Symbols.check_rounded),
                    onTap: () => choose(null),
                  ),
                  // Apple's systems speak with a compact voice until a better
                  // one is downloaded, which only their Settings can do.
                  if (isApple && isMobile && result.hasData && best == null)
                    ShioriSettingRow(
                      icon: Symbols.download_rounded,
                      title: l10n.book_voice_download,
                    ),
                  for (final v in list)
                    ShioriSettingRow(
                      title: '${v['name']}',
                      subtitle: about(v),
                      trailing: kept && sameVoice(v, chosen)
                          ? const Icon(Symbols.check_rounded)
                          : null,
                      onTap: () => choose(v),
                    ),
                  const SizedBox(height: ShioriSpace.s16),
                ],
              );
            },
          );
        },
      ),
    ),
  );
}
