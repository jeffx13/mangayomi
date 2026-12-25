import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/book_reader/book_page_theme.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/read_aloud/azure_speech_settings.dart';
import 'package:mangayomi/modules/read_aloud/azure_speech_setup.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud_skip_button.dart';
import 'package:mangayomi/modules/read_aloud/speech_rules_page.dart';
import 'package:mangayomi/modules/read_aloud/tts_settings_tab.dart';
import 'package:mangayomi/modules/read_aloud/voices.dart';
import 'package:mangayomi/modules/widgets/over_bar.dart';
import 'package:mangayomi/modules/widgets/sleep_panel.dart';
import 'package:mangayomi/modules/widgets/speed_panel.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/sleep_timer.dart';
import 'package:mangayomi/utils/speed_text.dart';

class ReadAloudBar extends ConsumerStatefulWidget {
  const ReadAloudBar({
    super.key,
    required this.colors,
    required this.away,
    required this.onFollow,
    required this.language,
  });

  final BookTheme colors;

  final bool away;
  final VoidCallback onFollow;

  final String language;

  @override
  ConsumerState<ReadAloudBar> createState() => _ReadAloudBarState();
}

class _ReadAloudBarState extends ConsumerState<ReadAloudBar> {
  /// On its glass, for the panels over it.
  final _glass = GlobalKey();

  late final _speed = ValueNotifier(ref.read(ttsSpeechRateStateProvider));

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      ttsSpeechRateStateProvider,
      (_, speed) => _speed.value = speed,
    );
  }

  @override
  void dispose() {
    _speed.dispose();
    super.dispose();
  }

  /// Opens [panel] over the bar, while the voice reads on.
  void _open(Widget panel) => unawaited(
    showOverBar(
      context,
      bar: (screen) => placeOf(_glass, screen),
      glass: (context, shown, child) => Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: BookGlass(
            page: widget.colors,
            radius: ShioriShape.sheet,
            opacity: shown,
            child: child,
          ),
        ),
      ),
      child: panel,
    ),
  );

  void _openSpeed() => _open(
    SpeedPanel(
      speed: _speed,
      usual: 1,
      within: TtsSpeechRateState.within,
      onDrag: NovelTtsService.instance.setSpeed,
      onSet: (speed) {
        ref.read(ttsSpeechRateStateProvider.notifier).set(speed);
        NovelTtsService.instance.setSpeed(speed);
      },
    ),
  );

  /// While the timer is off, a tap on the moon starts the time it had last.
  void _openSleep() {
    final ReadAloud(:sleeper, :setSleep, :sleepStops) = ref.read(
      readAloudProvider.notifier,
    );
    if (sleeper.value == null) {
      setSleep(
        Sleep.after(Duration(minutes: ref.read(sleepMinutesStateProvider))),
      );
    }
    _open(
      SleepPanel(
        timer: sleeper,
        stops: sleepStops,
        onSet: setSleep,
        guessed: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ReadAloudBar(:colors, :away, :onFollow, :language) = widget;
    final l10n = context.l10n;
    final tts = NovelTtsService.instance;
    final sleeper = ref.read(readAloudProvider.notifier).sleeper;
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
          padding: bookFloatingRoom,
          child: BookGlass(
            key: _glass,
            page: colors,
            radius: ShioriShape.sheet,
            child: IconTheme.merge(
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
                      // Clear of the glass's round corners.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          ShioriSpace.s16,
                          ShioriSpace.s8,
                          ShioriSpace.s16,
                          0,
                        ),
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : at / total,
                          minHeight: 3,
                          borderRadius: BorderRadius.circular(ShioriShape.pill),
                          color: colors.link,
                          backgroundColor: colors.fg.withValues(alpha: 0.12),
                        ),
                      ),
                      Row(
                        children: [
                          ReadAloudSkipButton(
                            forward: false,
                            onPressed: onFollow,
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: away ? onFollow : null,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 28,
                                  minWidth: double.infinity,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    4,
                                    12,
                                    0,
                                  ),
                                  child: Center(
                                    heightFactor: 1,
                                    child: away
                                        ? Text.rich(
                                            TextSpan(
                                              children: [
                                                WidgetSpan(
                                                  alignment:
                                                      PlaceholderAlignment
                                                          .middle,
                                                  child: Icon(
                                                    Symbols.my_location_rounded,
                                                    size: 16,
                                                    color: colors.link,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text:
                                                      ' ${l10n.tts_back_to_voice}',
                                                ),
                                              ],
                                            ),
                                            textAlign: TextAlign.center,
                                            style: small.copyWith(
                                              color: colors.fg,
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
                          ),
                          ReadAloudSkipButton(
                            forward: true,
                            onPressed: onFollow,
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          textDirection: TextDirection.ltr,
                          children: [
                            ValueListenableBuilder(
                              valueListenable: _speed,
                              builder: (context, speed, _) => button(
                                '${l10n.tts_speed}: ${speedText(speed)}',
                                words(speedText(speed)),
                                _openSpeed,
                              ),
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
                            ValueListenableBuilder(
                              valueListenable: sleeper.minutes,
                              builder: (context, left, _) => button(
                                left == null
                                    ? l10n.book_sleep_timer
                                    : '${l10n.book_sleep_timer}: '
                                          '${l10n.book_sleep_in(left)}',
                                SleepGlyph(sleeper),
                                _openSleep,
                              ),
                            ),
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
}

/// The choice is kept for that language.
void showVoicePicker(BuildContext context, String language) => unawaited(
  showShioriSheet<void>(
    context,
    title: context.l10n.book_voice,
    maxHeightFactor: 0.8,
    builder: (_) => _VoiceSheet(language),
  ),
);

class _VoiceSheet extends ConsumerStatefulWidget {
  const _VoiceSheet(this.language);

  final String language;

  @override
  ConsumerState<_VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends ConsumerState<_VoiceSheet> {
  late final _key = voiceKey(widget.language);
  late final _want = speechLocale(widget.language).toLowerCase();

  List<Voice>? _installed;

  /// Azure's, and the characters used this month; null without a key.
  ({List<Voice> voices, int used})? _azure;

  /// Whether all of Azure's voices show, rather than the first few.
  bool _all = false;

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // A voice may have been downloaded in iOS's Settings meanwhile.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_loadInstalled()),
    );
    unawaited(_loadInstalled());
    unawaited(_loadAzure());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _loadInstalled() async {
    List<Voice> voices;
    try {
      voices = await NovelTtsService.instance.getVoices();
    } catch (_) {
      voices = const [];
    }
    if (mounted) setState(() => _installed = _ours(voices)..sort(_order));
  }

  Future<void> _loadAzure() async {
    final set = (await AzureSpeechSettings.load()).isSet;
    final used = set ? await (await azureUsage()).charactersThisMonth() : 0;
    if (!mounted) return;
    setState(() => _azure = set ? (voices: azureFavorites, used: used) : null);
    if (!set) return;
    final voices = await azureVoices();
    if (mounted) setState(() => _azure = (voices: voices, used: used));
  }

  Future<void> _setUpAzure() async {
    if (!await showAzureSpeechSetup(context)) return;
    NovelTtsService.instance.retryCloud();
    await _loadAzure();
  }

  /// For Chinese text Cantonese's voices too, which can read it if asked to.
  List<Voice> _ours(List<Voice> voices) => [
    for (final key in {_key, if (_want.startsWith('zh')) 'yue'})
      for (final v in voices)
        if (voiceKey(v['locale'] ?? '') == key) v,
  ];

  int _order(Voice a, Voice b) {
    int rank(Voice v) => switch (v['quality']) {
      _ when voiceKey(v['locale'] ?? '') != _key => 3,
      'premium' => 0,
      'enhanced' => 1,
      _ => 2,
    };
    int region(Voice v) =>
        speechLocale(v['locale'] ?? '').toLowerCase() == _want ? 0 : 1;
    for (final order in [
      rank(a) - rank(b),
      region(a) - region(b),
      '${a['name']}'.compareTo('${b['name']}'),
    ]) {
      if (order != 0) return order;
    }
    return 0;
  }

  void _choose(Voice? v) =>
      ref.read(bookReaderOptionsProvider.notifier).set((o) {
        final voices = {...o.voices}..remove(_key);
        if (v != null) {
          voices[_key] = {
            for (final k in const [
              'engine',
              'name',
              'locale',
              'label',
              'identifier',
            ])
              k: ?v[k],
          };
        }
        o.voices = voices;
      });

  String _about(Voice v) {
    final l10n = context.l10n;
    final locale = v['locale'] ?? '';
    final cloud = isCloudVoice(v);
    return [
      if (cloud) 'Azure' else if (isApple) 'Apple',
      languageLabel(locale),
      // A dialect: zh-CN-sichuan.
      if (cloud) ...locale.split('-').skip(2),
      if (v['quality'] == 'premium') l10n.book_voice_premium,
      if (v['quality'] == 'enhanced') l10n.book_voice_enhanced,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final installed = _installed ?? const <Voice>[];
    final best =
        (_azure == null ? null : azureVoiceFor(_key)) ??
        bestVoice(installed, _want);
    final azure = _azure == null ? const <Voice>[] : _ours(_azure!.voices);
    final kept = ref.watch(bookReaderOptionsProvider).voices[_key];
    final chosen =
        kept != null &&
            (isCloudVoice(kept)
                ? _azure != null
                : installed.any((v) => sameVoice(v, kept)))
        ? kept
        : null;
    bool isChosen(Voice v) => chosen != null && sameVoice(v, chosen);
    Widget row(Voice v) => ShioriSettingRow(
      title: v['label'] ?? '${v['name']}',
      subtitle: _about(v),
      trailing: isChosen(v) ? const Icon(Symbols.check_rounded) : null,
      onTap: () => _choose(v),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TtsSettingsTab(inReader: true),
        ShioriSettingRow(
          icon: Symbols.spellcheck_rounded,
          title: l10n.speech_rules,
          arrow: true,
          onTap: () => unawaited(showSpeechRules(context)),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: ShioriGroupLabel(
            languageLabel(widget.language).split(' (').first,
          ),
        ),
        ShioriSettingRow(
          title: l10n.tts_voice_automatic,
          subtitle: best == null
              ? l10n.tts_voice_system
              : '${best['label'] ?? best['name']} · ${_about(best)}',
          trailing: chosen == null ? const Icon(Symbols.check_rounded) : null,
          onTap: () => _choose(null),
        ),
        for (final (i, v) in azure.indexed)
          if (_all || i < 4 || isChosen(v)) row(v),
        // Chosen, but no longer in the service's list.
        if (chosen != null && isCloudVoice(chosen) && !azure.any(isChosen))
          row(chosen),
        if (!_all && azure.length > 4)
          ShioriSettingRow(
            icon: Symbols.expand_more_rounded,
            title: l10n.show_more,
            onTap: () => setState(() => _all = true),
          ),
        for (final v in installed) row(v),
        ShioriSettingRow(
          icon: Symbols.cloud_rounded,
          title: l10n.tts_azure,
          subtitle: _azure == null
              ? l10n.tts_azure_about
              : l10n.tts_azure_usage(
                  NumberFormat.decimalPattern().format(_azure!.used),
                ),
          onTap: () => unawaited(_setUpAzure()),
        ),
        // Only Apple's Settings can download a better voice, and no app can open that page.
        if (isApple &&
            isMobile &&
            _installed != null &&
            best == null &&
            _azure == null)
          ShioriSettingRow(
            icon: Symbols.download_rounded,
            title: l10n.book_voice_download,
            subtitle: l10n.book_voice_download_how,
          ),
        const SizedBox(height: ShioriSpace.s16),
      ],
    );
  }
}
