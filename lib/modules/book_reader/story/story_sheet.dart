import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/story/book_story.dart';
import 'package:mangayomi/modules/book_reader/story/story_summaries.dart';
import 'package:mangayomi/modules/book_reader/story/story_text.dart';
import 'package:mangayomi/modules/lookup/ask_answer.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/ask_conversation.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/ask_settings.dart';
import 'package:mangayomi/modules/lookup/ask_texts.dart';
import 'package:mangayomi/modules/lookup/card_asks.dart';
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/lookup/lookup_limit.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Who [name] is, or the story so far without one.
Future<void> showStorySheet(
  BuildContext context,
  BookStory story,
  String? name,
) => showShioriSheet<void>(
  context,
  title: name ?? context.l10n.story_so_far,
  maxHeightFactor: 0.8,
  builder: (_) => _StorySheet(story, name),
);

/// What a request may hold, in tokens: a service's, and the device's model's.
const _room = 8000, _deviceRoom = 2000, _leastRoom = 1000;

const _fixedInSettings = {
  'noKey',
  'incomplete',
  'key',
  'credit',
  'plan',
  'access',
  'model',
};

class _StorySheet extends ConsumerStatefulWidget {
  const _StorySheet(this.story, this.name);

  final BookStory story;
  final String? name;

  @override
  ConsumerState<_StorySheet> createState() => _StorySheetState();
}

class _StorySheetState extends ConsumerState<_StorySheet> {
  final _field = TextEditingController();
  AskConversation? _ask;
  StoryUpTo? _upTo;
  StorySummary? _summary;
  late String _language;
  int? _firstSeen;
  bool _nothing = false;
  bool _long = false;
  bool _asking = false;
  var _left = _room;

  BookStory get _story => widget.story;
  BookReaderOptions get _options => ref.read(bookReaderOptionsProvider);
  String? get _name => widget.name;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final info = _story.book.info!;
    _language = askLanguage(
      _options,
      info.chinese ? 'zh' : info.language,
      languageCodeOf(Localizations.localeOf(context)),
    );
    unawaited(_start());
  }

  bool _started = false;

  Future<void> _start() async {
    await LookupKeys.load();
    final upTo = await _story.upTo();
    if (!mounted) return;
    if (upTo == null) return setState(() => _nothing = true);
    _upTo = upTo;
    if (_name case final name?) {
      final found = passagesOf(upTo.parts, name);
      if (found.isEmpty) return setState(() => _nothing = true);
      if (upTo.whole) _firstSeen = found.first.chapter;
    } else {
      final kept = await StorySummaries.of(_story.book.storyKey, _language);
      if (kept != null &&
          !isPast(kept, upTo.end['index'] as int, upTo.offset)) {
        _summary = kept;
      }
    }
    final device =
        askServiceId(_options) == deviceService ||
        askServiceId(_options).isEmpty;
    if (mounted) _converse(device ? _deviceRoom : _room);
  }

  StorySubject _subject(int room) {
    final upTo = _upTo!;
    final book = _story.book;
    final title = book.title;
    final author = book.manga.author ?? '';
    final chapters = chapterStarts(book.info!.ticks);
    if (_name case final name?) {
      return StorySubject(
        selection: name,
        title: title,
        author: author,
        heading: 'Passages that mention "$name", in the order of the book:',
        parts: pickPassages(passagesOf(upTo.parts, name), room),
      );
    }
    final before = _summary;
    var parts = upTo.parts;
    if (before != null) {
      final since = partsSince(
        upTo.sections,
        before,
        book.info!.starts,
        chapters,
      );
      // Nothing new: the latest chapter again, for a longer telling.
      parts = since.isEmpty ? [upTo.parts.last] : since;
    }
    return StorySubject(
      title: title,
      author: author,
      before: before?.text ?? '',
      heading: before == null
          ? 'The book up to the page being read, some of it only in parts:'
          : 'What came after, up to the page being read:',
      parts: soFar(parts, room - tokensFor(before?.text ?? '')),
    );
  }

  void _converse(int room) {
    _left = room;
    _ask?.dispose();
    final subject = _subject(room);
    final ask = _ask = AskConversation(
      subject,
      // The story by its place: the summary kept there changes what is sent.
      turns: keptTurns(
        _name == null
            ? 'story ${_story.book.storyKey} ${_upTo!.end['cfi']} $_language'
            : '${subject.context}\n$_language',
      ),
      route: () => askRoute(
        () => _options,
        language: () => _language,
        long: () => _long,
      ),
      device: askDeviceModel,
      tell: (id) => askTell(ref, id),
      learn: (asked, failure, took) => askLearn(ref, asked, failure, took),
    )..addListener(_heard);
    if (ask.turns.isEmpty) {
      ask.ask(null, _name == null ? storyQuestion : whoQuestion(_name!));
    }
    setState(() {});
  }

  void _heard() {
    if (!mounted) return;
    final turn = _ask!.turns.lastOrNull;
    final failure = turn?.failure;
    // Too much for the model: less of the book is sent.
    if (turn != null &&
        !turn.running &&
        !turn.heard &&
        _ask!.turns.length == 1 &&
        _left > _leastRoom &&
        (failure?.kind == 'tooLong' || (failure?.over ?? 0) > 0)) {
      final ask = _ask!..removeListener(_heard);
      scheduleMicrotask(() {
        if (!mounted || ask != _ask) return;
        ask.clear();
        _converse(_left ~/ 2);
      });
    }
    if (_name == null &&
        turn != null &&
        !turn.running &&
        turn.heard &&
        failure == null) {
      final upTo = _upTo!;
      unawaited(
        StorySummaries.keep(_story.book.storyKey, _language, (
          section: upTo.end['index'] as int,
          offset: upTo.offset,
          text: turn.answer,
        )),
      );
    }
    setState(() {});
  }

  @override
  void dispose() {
    _ask?.dispose();
    _field.dispose();
    super.dispose();
  }

  void _send() {
    final text = _field.text.trim();
    if (text.isEmpty || (_ask?.running ?? true)) return;
    _field.clear();
    _ask!.ask(null, text);
  }

  String _caption(AppLocalizations l10n) {
    final chapter = _upTo?.chapter;
    final weeks = _story.weeksAway;
    return [
      if (_name == null && weeks > 0) l10n.story_last_read(weeks),
      chapter == null
          ? l10n.story_up_to_page
          : l10n.story_up_to_chapter('$chapter'),
      if (_firstSeen case final first?) l10n.story_first_seen('$first'),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final turns = _ask?.turns ?? const <AskTurn>[];
    // A longer story takes the short one's place.
    final shown = _name == null && turns.isNotEmpty
        ? [
            turns.last.answer.isEmpty && turns.length > 1
                ? turns[turns.length - 2]
                : turns.last,
          ]
        : turns;
    final running = _ask?.running ?? false;
    final answered = turns.firstOrNull?.answer.isNotEmpty ?? false;
    final muted = tokens.text.meta.copyWith(color: tokens.color.fgMuted);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        0,
        ShioriSpace.s16,
        ShioriSpace.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ShioriSpace.s8,
        children: [
          if (_nothing)
            Text(l10n.story_nothing, style: muted)
          else if (_upTo == null)
            const LookupSkeleton.text()
          else ...[
            Text(_caption(l10n), style: muted),
            for (final turn in shown) ...[
              if (_name != null && turn != turns.first)
                Padding(
                  padding: const EdgeInsets.only(top: ShioriSpace.s8),
                  child: Text(
                    turn.own,
                    style: tokens.text.row.copyWith(
                      color: tokens.color.fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (turn.answer.isNotEmpty) AskAnswer(turn.answer),
            ],
            if (turns.lastOrNull case final turn?) ..._state(context, turn),
            if (running)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ShioriButton.quiet(
                  label: l10n.ask_stop,
                  onPressed: _ask!.stop,
                ),
              )
            else if (answered && _name != null)
              Wrap(
                spacing: ShioriSpace.s8,
                runSpacing: ShioriSpace.s8,
                children: [
                  ShioriButton.secondary(
                    label: l10n.story_all_places,
                    onPressed: () {
                      Navigator.of(context).pop();
                      _story.findPlaces(_name!, _upTo!.end);
                    },
                  ),
                  if (!_asking)
                    ShioriButton.quiet(
                      label: l10n.story_ask_more,
                      onPressed: () => setState(() => _asking = true),
                    ),
                ],
              )
            else if (answered)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ShioriButton.secondary(
                  label: l10n.story_longer,
                  onPressed: () {
                    _long = true;
                    _ask!.ask(null, longerQuestion);
                  },
                ),
              ),
            if (_asking) _questionField(context),
          ],
        ],
      ),
    );
  }

  /// The word card's field for one's own question.
  Widget _questionField(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final c = tokens.color;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(ShioriShape.pill),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: _field,
      autofocus: true,
      minLines: 1,
      maxLines: 3,
      textInputAction: TextInputAction.send,
      onSubmitted: (_) => _send(),
      style: tokens.text.body.copyWith(color: c.fg),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: c.ink2,
        hintText: l10n.ask_about(_name!),
        hintStyle: tokens.text.body.copyWith(color: c.fgMuted),
        hintMaxLines: 1,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(
          ShioriSpace.s16,
          ShioriSpace.s12,
          0,
          ShioriSpace.s12,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        suffixIcon: IconButton(
          tooltip: l10n.ask_send,
          icon: const Icon(Symbols.arrow_upward_rounded),
          onPressed: _send,
        ),
      ),
    );
  }

  /// What stands under the last answer: the wait, a failure, what was sent.
  List<Widget> _state(BuildContext context, AskTurn turn) {
    final l10n = context.l10n;
    final muted = context.shiori.text.meta.copyWith(
      color: context.shiori.color.fgMuted,
    );
    final failure = turn.failure;
    String model(String id) => askConfig(_options, id)?.model ?? '';
    Widget settings() => ShioriButton.quiet(
      label: l10n.ask_settings,
      onPressed: () => unawaited(
        showAskSettings(context, service: turn.by).then((_) {
          if (mounted) _ask?.retry(turn);
        }),
      ),
    );
    return [
      if (turn.running && !turn.heard) ...[
        Text(
          turn.by.isEmpty
              ? l10n.ask_thinking
              : l10n.ask_asking(askServiceName(context, turn.by)),
          style: muted,
        ),
        const LookupSkeleton.text(),
      ],
      if (failure != null)
        if (failure.kind == 'limit')
          LookupLimit(
            failure,
            service: turn.by,
            seconds: turn.again,
            ways: [
              ShioriButton.secondary(
                label: l10n.retry,
                onPressed: () => _ask!.retry(turn),
              ),
            ],
          )
        else ...[
          Text(
            failure.kind == 'setup'
                ? askDeviceReason(context, failure.detail) ?? l10n.ask_who
                : askFailureText(
                    context,
                    failure,
                    service: turn.by,
                    model: model(turn.by),
                  ),
            style: muted,
          ),
          Wrap(
            spacing: ShioriSpace.s8,
            children: [
              ShioriButton.secondary(
                label: l10n.retry,
                onPressed: () => _ask!.retry(turn),
              ),
              if (failure.kind == 'setup' ||
                  _fixedInSettings.contains(failure.kind))
                settings(),
            ],
          ),
        ],
      if (turn.told case final id? when turn.heard)
        Text(
          id == deviceService
              ? l10n.ask_sent_device
              : [
                  l10n.story_sent(askServiceName(context, id)),
                  if (id == 'gemini') l10n.story_sent_free,
                ].join(' '),
          style: muted,
        ),
    ];
  }
}
