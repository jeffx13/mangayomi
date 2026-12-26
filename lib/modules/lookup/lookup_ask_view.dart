import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/lookup/ask_answer.dart';
import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/modules/lookup/ask_conversation.dart';
import 'package:mangayomi/modules/lookup/ask_questions.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/ask_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart';
import 'package:mangayomi/modules/lookup/lookup_limit.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

String askKindName(BuildContext context, AskKind kind) => switch (kind) {
  AskKind.meaning => context.l10n.ask_meaning,
  AskKind.grammar => context.l10n.ask_grammar,
  AskKind.simpler => context.l10n.ask_simpler,
  AskKind.background => context.l10n.ask_background,
  AskKind.examples => context.l10n.ask_examples,
};

class LookupAskView extends StatefulWidget {
  const LookupAskView({
    super.key,
    required this.conversation,
    required this.term,
    required this.offers,
    required this.device,
    required this.nobody,
    required this.saying,
    required this.scroll,
    required this.modelOf,
    required this.onSay,
    required this.onSettings,
    required this.onOtherModel,
    required this.onKeyless,
    required this.onOwnKey,
    required this.onWriting,
    this.onSaveNote,
    this.onWho,
  });

  final AskConversation conversation;

  /// Empty for a passage.
  final String term;

  final List<AskOffer> offers;

  /// Says why the device's model can't answer.
  final String device;

  /// Whether nothing is there to answer yet.
  final bool nobody;

  /// What the voice is saying.
  final String? saying;
  final Widget Function(Widget child) scroll;

  /// The model a service is set to, which a failure names.
  final String Function(String service) modelOf;

  /// Says an answer, or ends it.
  final void Function(String text, String language) onSay;
  final VoidCallback onSettings;
  final ValueChanged<String> onOtherModel;

  /// Takes the service that needs no key, or opens those that take one.
  final VoidCallback onKeyless, onOwnKey;

  /// The question field got the keyboard.
  final VoidCallback onWriting;

  /// Null where no word can be saved.
  final ValueChanged<String>? onSaveNote;

  /// Null where the selection can't be asked about as a name.
  final VoidCallback? onWho;

  @override
  State<LookupAskView> createState() => _LookupAskViewState();
}

class _LookupAskViewState extends State<LookupAskView> {
  late final _field = TextEditingController(text: widget.conversation.draft);
  late final FocusNode _focus = FocusNode()
    ..addListener(() {
      if (_focus.hasFocus) widget.onWriting();
    });

  /// Each turn's place, and how much of the last one asked was scrolled to.
  final _keys = Expando<GlobalKey>();
  late ({int turns, AskTurn? turn, bool heard, bool running}) _seen = _newest;

  /// Whether a finger moved the text since the last question.
  bool _moved = false;

  ({int turns, AskTurn? turn, bool heard, bool running}) get _newest {
    final conversation = widget.conversation;
    final turn = conversation.latest ?? conversation.turns.lastOrNull;
    return (
      turns: conversation.turns.length,
      turn: turn,
      heard: turn?.heard ?? false,
      running: conversation.running,
    );
  }

  @override
  void dispose() {
    widget.conversation.draft = _field.text;
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    final text = _field.text.trim();
    if (text.isEmpty || widget.conversation.running) return;
    _field.clear();
    _focus.unfocus();
    widget.conversation.ask(null, text);
  }

  /// A new question goes to the top, and again as its answer begins and ends,
  /// but not from under a finger.
  void _followNewest() {
    final now = _newest;
    if (now == _seen) return;
    if (now.turns != _seen.turns || now.turn != _seen.turn) _moved = false;
    _seen = now;
    final turn = now.turn;
    if (turn == null || now.turns < 2 || _moved) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final place = _keys[turn]?.currentContext;
      if (place == null || !place.mounted) return;
      Scrollable.ensureVisible(
        place,
        duration: ShioriMotion.of(context, ShioriMotion.fast),
      );
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.conversation,
    builder: (context, _) {
      final turns = widget.conversation.turns;
      final running = widget.conversation.running;
      final failed = turns.lastOrNull?.failure;
      final setup = failed?.kind == 'setup' || widget.nobody && !running;
      _followNewest();
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: NotificationListener<ScrollStartNotification>(
              onNotification: (scroll) {
                if (scroll.dragDetails != null) _moved = true;
                return false;
              },
              child: widget.scroll(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.onWho case final who? when !setup)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: LookupChip(context.l10n.story_who, onTap: who),
                      ),
                    for (final turn in turns)
                      if (turn.failure?.kind != 'setup')
                        KeyedSubtree(
                          key: _keys[turn] ??= GlobalKey(),
                          child: _turn(context, turn),
                        ),
                    if (setup)
                      _setUp(context, failed?.detail ?? widget.device)
                    else if (!running)
                      _offers(context, turns),
                  ],
                ),
              ),
            ),
          ),
          if (!setup) _ownQuestion(context, running),
        ],
      );
    },
  );

  TextStyle _faint(BuildContext context) => context.shiori.text.meta.copyWith(
    color: context.shiori.color.fgMuted,
    fontWeight: FontWeight.w400,
  );

  /// Flush with the text above it.
  ButtonStyle _small(BuildContext context) => TextButton.styleFrom(
    minimumSize: Size.square(lookupRowHeight(context)),
    padding: EdgeInsets.zero,
  );

  Widget _turn(BuildContext context, AskTurn turn) {
    final l10n = context.l10n;
    final c = context.shiori.color;
    final asked = switch (turn.kind) {
      null => turn.own,
      final kind => askKindName(context, kind),
    };
    final failure = turn.failure;
    final waiting = turn.running && !turn.heard;
    final answered = turn.answer.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          // As tall before the answer's button is there as after.
          constraints: BoxConstraints(minHeight: lookupRowHeight(context)),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    asked,
                    style: context.shiori.text.row.copyWith(
                      color: c.fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (answered)
                _iconButton(
                  context,
                  Symbols.refresh_rounded,
                  l10n.ask_again,
                  widget.conversation.running
                      ? null
                      : () => widget.conversation.retry(turn),
                ),
            ],
          ),
        ),
        if (turn.instead case final instead?) ...[
          Text(
            l10n.ask_stood_in(
              askFailureText(
                context,
                instead.failure,
                service: instead.service,
                model: widget.modelOf(instead.service),
              ),
            ),
            style: _faint(context),
          ),
          if (_fixedInSettings.contains(instead.failure.kind))
            TextButton(
              style: _small(context),
              onPressed: widget.onSettings,
              child: Text(l10n.ask_settings),
            ),
          const SizedBox(height: 4),
        ],
        if (answered)
          Opacity(
            // The one before, until another comes.
            opacity: waiting ? Alphas.disabled : 1,
            child: AskAnswer(turn.answer),
          ),
        if (waiting) ...[
          Semantics(
            // A count is not read out each second.
            liveRegion: turn.seconds < _countsFrom,
            child: Text(
              turn.by.isEmpty
                  ? l10n.ask_thinking
                  : turn.seconds < _countsFrom
                  ? l10n.ask_asking(askServiceName(context, turn.by))
                  : l10n.ask_thinking_for(_asked(context, turn), turn.seconds),
              style: _faint(context),
            ),
          ),
          if (!answered) const LookupSkeleton.text(),
          const SizedBox(height: 8),
        ],
        if (failure != null)
          if (failure.kind == 'limit')
            LookupLimit(
              failure,
              service: turn.by,
              seconds: turn.again,
              ways: [
                ShioriButton.secondary(
                  label: l10n.ask_other_model,
                  onPressed: () => widget.onOtherModel(turn.by),
                ),
                ShioriButton.quiet(
                  label: l10n.retry,
                  onPressed: () => widget.conversation.retry(turn),
                ),
              ],
            )
          else ...[
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                askFailureText(
                  context,
                  failure,
                  service: turn.by,
                  model: widget.modelOf(turn.by),
                ),
                style: _faint(context),
              ),
            ),
            Wrap(
              spacing: 20,
              children: [
                // One with an answer has its own button for it.
                if (!answered)
                  TextButton(
                    style: _small(context),
                    onPressed: () => widget.conversation.retry(turn),
                    child: Text(l10n.retry),
                  ),
                if (_fixedInSettings.contains(failure.kind))
                  TextButton(
                    style: _small(context),
                    onPressed: widget.onSettings,
                    child: Text(l10n.ask_settings),
                  ),
              ],
            ),
          ],
        if (!turn.running && answered) _byline(context, turn),
        if (turn.told case final id? when !waiting)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(askSentNote(context, id), style: _faint(context)),
          ),
      ],
    );
  }

  /// From then on the card says how long it has waited.
  static const _countsFrom = 5;

  /// The model asked, or the service where it has no name.
  String _asked(BuildContext context, AskTurn turn) {
    final model = widget.modelOf(turn.by).split('/').last;
    return model.isEmpty ? askServiceName(context, turn.by) : model;
  }

  static const _fixedInSettings = {
    'noKey',
    'incomplete',
    'key',
    'credit',
    'plan',
    'access',
    'model',
  };

  Widget _iconButton(
    BuildContext context,
    IconData icon,
    String tip,
    VoidCallback? onPressed,
  ) => IconButton(
    tooltip: tip,
    iconSize: context.shiori.scaled(20),
    padding: EdgeInsets.zero,
    constraints: BoxConstraints.tightFor(
      width: context.shiori.density.minTarget,
      height: lookupRowHeight(context),
    ),
    icon: Icon(icon),
    onPressed: onPressed,
  );

  Widget _byline(BuildContext context, AskTurn turn) {
    final l10n = context.l10n;
    final from = turn.from;
    final said = spokenAnswer(turn.answer);
    final saying = widget.saying == said;
    Widget button(IconData icon, String tip, VoidCallback onPressed) =>
        _iconButton(context, icon, tip, onPressed);
    return Row(
      children: [
        Expanded(
          child: Text(
            from == null || from.model.isEmpty
                ? askServiceName(context, from?.service ?? turn.by)
                : from.model,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _faint(context),
          ),
        ),
        button(
          saying ? Symbols.stop_rounded : Symbols.volume_up_rounded,
          saying ? l10n.ask_stop : l10n.ask_listen,
          () => widget.onSay(said, from?.language ?? ''),
        ),
        button(Symbols.content_copy_rounded, l10n.book_copy, () async {
          await Clipboard.setData(
            ClipboardData(text: plainAnswer(turn.answer)),
          );
          if (context.mounted) botToast(context.l10n.book_copied, second: 2);
        }),
        if (widget.onSaveNote case final keep?)
          button(
            Symbols.note_add_rounded,
            l10n.ask_save_note,
            () => keep(plainAnswer(turn.answer)),
          ),
      ],
    );
  }

  Widget _setUp(BuildContext context, String device) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final c = tokens.color;
    Widget way(IconData icon, String name, String about, VoidCallback? take) =>
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Material(
            type: MaterialType.transparency,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(ShioriShape.card),
              side: BorderSide(color: c.hairline),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: take,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 10, 10),
                child: Row(
                  children: [
                    Icon(icon, size: tokens.scaled(22), color: c.fgMuted),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: tokens.text.body.copyWith(
                              color: take == null ? c.fgMuted : c.fg,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                          ),
                          Text(about, style: _faint(context)),
                        ],
                      ),
                    ),
                    if (take != null)
                      Icon(
                        Symbols.chevron_right_rounded,
                        size: tokens.scaled(20),
                        color: c.fgMuted,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.ask_who,
          style: tokens.text.body.copyWith(
            color: c.fg,
            fontWeight: FontWeight.w700,
          ),
        ),
        // Why the device's own model doesn't, where there could be one.
        if (askDeviceReason(context, device) case final reason?)
          way(Symbols.smartphone_rounded, l10n.ask_this_iphone, reason, null),
        way(
          Symbols.cloud_rounded,
          aiService('ovh')!.name,
          l10n.ask_keyless_note,
          widget.onKeyless,
        ),
        way(
          Symbols.key_rounded,
          l10n.ask_own_key,
          l10n.ask_own_key_about,
          widget.onOwnKey,
        ),
      ],
    );
  }

  /// One asked before is marked, and is asked again in its place.
  Widget _offers(BuildContext context, List<AskTurn> turns) {
    final offers = [
      if (turns.every((t) => t.kind != AskKind.meaning))
        (name: context.l10n.ask_meaning, kind: AskKind.meaning, own: ''),
      for (final offer in widget.offers)
        (
          name: switch (offer.kind) {
            null => offer.own,
            final kind => askKindName(context, kind),
          },
          kind: offer.kind,
          own: offer.own,
        ),
    ];
    final mark = (icon: Symbols.refresh_rounded, name: context.l10n.ask_again);
    return Wrap(
      spacing: 6,
      children: [
        for (final offer in offers)
          if (turns.lastWhereOrNull(
                (t) => t.kind == offer.kind && t.own == offer.own,
              )
              case final asked)
            LookupChip(
              offer.name,
              mark: asked == null ? null : mark,
              onTap: () => asked == null
                  ? widget.conversation.ask(offer.kind, offer.own)
                  : widget.conversation.retry(asked),
            ),
      ],
    );
  }

  Widget _ownQuestion(BuildContext context, bool running) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final c = tokens.color;
    final size = tokens.scaled(36);
    Widget button(
      IconData icon,
      String tip,
      VoidCallback onPressed, {
      bool ready = false,
    }) => IconButton(
      tooltip: tip,
      padding: EdgeInsets.zero,
      iconSize: tokens.scaled(22),
      style: IconButton.styleFrom(
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        backgroundColor: ready ? c.accent : c.ink3,
        foregroundColor: ready ? c.onAccent : c.fg,
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      icon: Icon(icon, fill: 1),
      onPressed: onPressed,
    );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(ShioriShape.pill),
      borderSide: BorderSide.none,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: TextField(
        controller: _field,
        focusNode: _focus,
        minLines: 1,
        maxLines: 3,
        textInputAction: TextInputAction.send,
        onSubmitted: (_) => _send(),
        style: tokens.text.body.copyWith(color: c.fg),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: c.ink2,
          hintText: widget.term.isEmpty
              ? l10n.ask_field_hint
              : l10n.ask_about(widget.term),
          hintStyle: tokens.text.body.copyWith(color: c.fgMuted),
          // One that wraps would take the answers' room at large text.
          hintMaxLines: 1,
          contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 12, 0, 12),
          border: border,
          enabledBorder: border,
          focusedBorder: border,
          suffixIconConstraints: const BoxConstraints(),
          suffixIcon: running
              ? button(
                  Symbols.stop_rounded,
                  l10n.ask_stop,
                  widget.conversation.stop,
                )
              : ValueListenableBuilder(
                  valueListenable: _field,
                  builder: (context, field, _) => button(
                    Symbols.arrow_upward_rounded,
                    l10n.ask_send,
                    _send,
                    ready: field.text.trim().isNotEmpty,
                  ),
                ),
        ),
      ),
    );
  }
}
