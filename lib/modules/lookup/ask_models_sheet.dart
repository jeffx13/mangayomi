import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/lookup/ask_conversation.dart';
import 'package:mangayomi/modules/lookup/model_ratings.dart';
import 'package:mangayomi/modules/lookup/model_ratings_file.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/ask_models.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/ask_texts.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// The model picked, or a name typed; null for none.
Future<String?> pickAskModel(BuildContext context, AiConfig config) =>
    showShioriSheet<String>(
      context,
      title: context.l10n.book_translator_model,
      scrollable: false,
      builder: (_) => _Models(config),
    );

/// Lets a model of the service [id] be picked and keeps it; whether another was.
Future<bool> changeAskModel(BuildContext context, String id) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final config = askConfig(container.read(bookReaderOptionsProvider), id)!;
  final model = await pickAskModel(context, config);
  if (model == null || model == config.model) return false;
  container.read(bookReaderOptionsProvider.notifier).set((o) {
    if (id == 'custom') {
      o.aiModel = model;
    } else {
      // The default is not kept, so that it can move on.
      o.askModels = {...o.askModels, id: model}
        ..removeWhere((_, m) => m.isEmpty || m == aiService(id)?.model);
    }
  });
  return true;
}

/// A null [failure] is an answer.
void keepTried(
  ProviderContainer container,
  AiConfig asked,
  AiFailure? failure,
  Duration took,
) {
  final known = container.read(bookReaderOptionsProvider).askTried;
  if (tried(known, asked, failure, took: took) case final now?) {
    container
        .read(bookReaderOptionsProvider.notifier)
        .set((o) => o.askTried = now);
  }
}

class _Models extends ConsumerStatefulWidget {
  const _Models(this.config);
  final AiConfig config;

  @override
  ConsumerState<_Models> createState() => _ModelsState();
}

typedef _Groups = ({
  List<AiModel> works,
  List<AiModel> untried,
  List<AiModel> fail,
});

class _ModelsState extends ConsumerState<_Models> {
  late final Future<AiOffer> _offer = widget.config.url.isEmpty
      ? Future.value(AiOffer(widget.config, const []))
      : aiModels(widget.config);
  String _query = '';

  /// The models of the last check in its order, and those yet to answer.
  var _asked = const <String>{}, _waiting = <String>{};

  /// Ends the check under way, if one is.
  Completer<void>? _stop;

  /// Null until the reader has said.
  bool? _failShown;

  /// Failures that say nothing of the model itself.
  final _unknown = <String, AiFailure>{};

  @override
  void initState() {
    super.initState();
    // How good the models are; the list does without until then.
    unawaited(
      loadModelRatings(refresh: true).then((_) {
        if (mounted) setState(() {});
      }),
    );
  }

  Future<void> _check(List<AiModel> models) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final options = ref.read(bookReaderOptionsProvider);
    final question = askCheckQuestion(
      language: languageCodeOf(Localizations.localeOf(context)),
      long: options.askLong,
    );
    final stop = Completer<void>();
    setState(() {
      _asked = {for (final m in models) m.id};
      _waiting = {..._asked};
      _stop = stop;
      _unknown.clear();
    });
    await tryModels(
      widget.config,
      _asked,
      question: question,
      within: Duration(seconds: options.askPatience),
      stop: stop.future,
      gone: () => !mounted,
      tell: (asked, failure, took) {
        // Stopped by the person: nothing came of it.
        if (failure?.kind == 'stopped') return;
        keepTried(container, asked, failure, took);
        if (!mounted) return;
        setState(() {
          _waiting.remove(asked.model);
          if (failure != null && ModelUse.after(failure) == null) {
            _unknown[asked.model] = failure;
          }
        });
      },
    );
    if (mounted) setState(() => _stop = null);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _offer,
    builder: (context, r) {
      final offer = r.data;
      final typed = _query.trim();
      final seen = offer?.seen(_tried) ?? const <String, TriedModel>{};
      final uses = offer?.uses(_tried) ?? const <String, ModelUse>{};
      final groups = _grouped(offer, typed.toLowerCase(), uses, seen);
      final all = [...groups.works, ...groups.untried, ...groups.fail];
      final rows = [
        if (typed.isNotEmpty &&
            !(offer?.models.any((m) => m.id == typed) ?? false))
          () => ShioriChoiceRow(
            title: typed,
            selected: false,
            onTap: () => Navigator.pop(context, typed),
          ),
        if (offer != null)
          ..._listed(context, groups, uses, seen, searched: typed.isNotEmpty)
        else if (r.hasError)
          () => _note(_why(context, aiFailureOfError(r.error!)))
        else
          () => const Padding(
            padding: EdgeInsets.all(ShioriSpace.s24),
            child: Center(child: CircularProgressIndicator()),
          ),
      ];
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
            child: Wrap(
              spacing: ShioriSpace.s8,
              children: [
                for (final (by, label) in [
                  (AskSort.both, context.l10n.ask_sort_both),
                  (AskSort.fast, context.l10n.ask_sort_fast),
                  (AskSort.smart, context.l10n.ask_sort_smart),
                ])
                  ChoiceChip(
                    label: Text(label),
                    showCheckmark: false,
                    selected: _sort == by,
                    onSelected: (_) => ref
                        .read(bookReaderOptionsProvider.notifier)
                        .set((o) => o.askSort = by.name),
                  ),
              ],
            ),
          ),
          const SizedBox(height: ShioriSpace.s8),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpace.s16,
              0,
              ShioriSpace.s16,
              ShioriSpace.s8,
            ),
            child: ShioriSearchField(
              hint: context.l10n.search,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (v) {
                if (v.trim().isNotEmpty) Navigator.pop(context, v.trim());
              },
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.only(
                bottom:
                    ShioriSpace.s8 +
                    (all.isEmpty ? MediaQuery.paddingOf(context).bottom : 0),
              ),
              itemCount: rows.length,
              itemBuilder: (_, i) => rows[i](),
            ),
          ),
          if (all.isNotEmpty) _foot(context, all),
        ],
      );
    },
  );

  AskSort get _sort =>
      AskSort.values.asNameMap()[ref.watch(
        bookReaderOptionsProvider.select((o) => o.askSort),
      )] ??
      AskSort.both;

  TriedModels get _tried =>
      ref.watch(bookReaderOptionsProvider.select((o) => o.askTried));

  String _why(BuildContext context, AiFailure failure) => askFailureText(
    context,
    failure.kind == 'key' && widget.config.key.isEmpty
        ? const AiFailure('noKey')
        : failure,
    service: widget.config.service.id,
  );

  Widget _note(String text) => Padding(
    padding: const EdgeInsets.all(ShioriSpace.s24),
    child: Text(text, textAlign: TextAlign.center),
  );

  _Groups _grouped(
    AiOffer? offer,
    String query,
    Map<String, ModelUse> uses,
    Map<String, TriedModel> seen,
  ) {
    final _Groups groups = (works: [], untried: [], fail: []);
    if (offer == null) return groups;
    final sorted = sortModels(
      offer.models.where((m) => m.id.toLowerCase().contains(query)),
      _sort,
      score: (m) => modelRatings.rate(m.id)?.score,
      seconds: (m) => seen[m.id]?.seconds,
    );
    for (final m in sorted) {
      (switch (uses[m.id]) {
        ModelUse.works => groups.works,
        null => groups.untried,
        _ => groups.fail,
      }).add(m);
    }
    return groups;
  }

  List<Widget Function()> _listed(
    BuildContext context,
    _Groups groups,
    Map<String, ModelUse> uses,
    Map<String, TriedModel> seen, {
    required bool searched,
  }) {
    final l10n = context.l10n;
    final (:works, :untried, :fail) = groups;
    if (works.isEmpty && untried.isEmpty && fail.isEmpty) {
      return [if (!searched) () => _note(l10n.ask_no_models)];
    }
    final failShown =
        _failShown ??
        (works.isEmpty && untried.isEmpty ||
            fail.any((m) => m.id == widget.config.model));
    Widget heading(String title, List<AiModel> models, {Widget? trailing}) =>
        ShioriSectionHeader(
          overline: true,
          title: title,
          count: models.length,
          actionLabel: l10n.ask_models_check,
          onAction: _stop == null ? () => _check(models) : null,
          trailing: trailing,
        );
    Iterable<Widget Function()> rows(List<AiModel> models) => models.map(
      (m) =>
          () => _row(context, m, uses[m.id], seen[m.id]),
    );
    return [
      if (works.isNotEmpty) ...[
        () => heading(l10n.ask_models_works, works),
        ...rows(works),
      ],
      if (untried.isNotEmpty) ...[
        () => heading(l10n.ask_models_untried, untried),
        ...rows(untried),
      ],
      if (fail.isNotEmpty) ...[
        // A search finds them where they are.
        if (searched)
          () => heading(l10n.ask_models_fail, fail)
        else
          () => Semantics(
            expanded: failShown,
            child: InkWell(
              onTap: () => setState(() => _failShown = !failShown),
              child: heading(
                l10n.ask_models_fail,
                fail,
                trailing: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: ShioriSpace.s8,
                  ),
                  child: Icon(
                    failShown
                        ? Symbols.expand_less_rounded
                        : Symbols.expand_more_rounded,
                    color: context.shiori.color.fgMuted,
                  ),
                ),
              ),
            ),
          ),
        if (searched || failShown) ...rows(fail),
      ],
      () => Padding(
        padding: const EdgeInsets.all(ShioriSpace.s16),
        child: Text(
          [
            if ([
              ...works,
              ...untried,
              ...fail,
            ].any((m) => modelRatings.rate(m.id) != null))
              l10n.ask_scores_from,
            l10n.ask_models_check_about,
          ].join('\n\n'),
          style: context.shiori.text.meta.copyWith(
            color: context.shiori.color.fgMuted,
          ),
        ),
      ),
    ];
  }

  /// How long to wait and the check of [all] listed, or how far one is.
  Widget _foot(BuildContext context, List<AiModel> all) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    // What keeps all from answering stands here, not in each row.
    final why = _unknown.values.where((f) => _ofAll(f.kind)).firstOrNull;
    final stop = _stop;
    final done = _asked.length - _waiting.length;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: tokens.color.hairline)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          ShioriSpace.s16,
          ShioriSpace.s12,
          ShioriSpace.s16,
          ShioriSpace.s12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ShioriSpace.s8,
          children: [
            if (why != null)
              Text(
                _why(context, why),
                style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
              ),
            if (stop == null)
              Row(
                spacing: ShioriSpace.s8,
                children: [
                  const _Patience(),
                  Expanded(
                    child: ShioriButton(
                      label: l10n.ask_models_check_all(all.length),
                      onPressed: () => _check(all),
                    ),
                  ),
                ],
              )
            else
              Row(
                spacing: ShioriSpace.s8,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: ShioriSpace.s8,
                      children: [
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            l10n.ask_models_checking(done, _asked.length),
                            style: tokens.text.row,
                          ),
                        ),
                        ShioriProgressBar(
                          value: done / _asked.length,
                          height: 3,
                          color: tokens.color.accentInk,
                        ),
                      ],
                    ),
                  ),
                  ShioriButton.quiet(
                    label: l10n.source_check_stop,
                    onPressed: stop.isCompleted
                        ? null
                        : () => setState(stop.complete),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// Whether the failure [kind] would meet every model: the key, the network,
  /// or the limit of a service without a key.
  bool _ofAll(String kind) =>
      kind == 'key' ||
      kind == 'network' ||
      kind == 'limit' && widget.config.service.group == AiGroup.keyless;

  Widget _row(
    BuildContext context,
    AiModel m,
    ModelUse? use,
    TriedModel? seen,
  ) {
    final l10n = context.l10n;
    final asking =
        _stop != null &&
        _waiting.take(modelsAtOnce(widget.config)).contains(m.id);
    final unknown = _unknown[m.id];
    final said = [
      if (m.id == widget.config.service.model) l10n.ask_suggested,
      if (m.free ?? false) l10n.ask_model_free,
      ...switch (use) {
        ModelUse.credit => [l10n.ask_model_credit],
        ModelUse.access => [l10n.ask_model_access],
        ModelUse.unfit => [l10n.ask_model_unfit],
        ModelUse.slow => [
          if (seen?.seconds case final s?) l10n.ask_model_slow(s.round()),
          if (seen != null) _day(context, seen.at),
        ],
        // Under its heading a row need not say so.
        ModelUse.works => const <String>[],
        null => [
          if (unknown != null && !_ofAll(unknown.kind)) _why(context, unknown),
        ],
      },
    ].join(' · ');
    final speed = use == ModelUse.works || use == ModelUse.slow
        ? seen?.seconds
        : null;
    final rating = modelRatings.rate(m.id);
    return ShioriChoiceRow(
      title: m.id,
      subtitle: said.isEmpty ? null : said,
      below: speed == null && rating == null
          ? null
          : _Bars(seconds: speed, slow: use == ModelUse.slow, rating: rating),
      selected: m.id == widget.config.model,
      action: asking ? const ShioriLoading.inline() : null,
      onTap: () => Navigator.pop(context, m.id),
    );
  }

  String _day(BuildContext context, DateTime at) {
    final now = DateTime.now();
    final day = DateTime(at.year, at.month, at.day);
    return day == DateTime(now.year, now.month, now.day)
        ? context.l10n.today
        : day == DateTime(now.year, now.month, now.day - 1)
        ? context.l10n.yesterday
        : DateFormat.MMMd(dateLocale(context)).format(at);
  }
}

/// How long a model may take over its answer to a check.
class _Patience extends ConsumerWidget {
  const _Patience();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final now = ref.watch(
      bookReaderOptionsProvider.select((o) => o.askPatience),
    );
    return ShioriMenuAnchor(
      menuChildren: [
        for (final seconds in const [5, 10, 20, 30, 60])
          ShioriMenuEntry(
            ShioriMenuItem(
              label: l10n.ask_model_seconds('$seconds'),
              checked: seconds == now,
              onSelected: () => ref
                  .read(bookReaderOptionsProvider.notifier)
                  .set((o) => o.askPatience = seconds),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            ShioriSpace.s16,
            ShioriSpace.s4,
            ShioriSpace.s16,
            ShioriSpace.s8,
          ),
          child: SizedBox(
            width: tokens.scaled(200),
            child: Text(
              l10n.ask_models_patience_about,
              style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
            ),
          ),
        ),
      ],
      builder: (context, controller, _) => Tooltip(
        message: l10n.ask_models_patience,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: Size(0, tokens.density.minTarget),
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s12),
            shape: const StadiumBorder(),
            side: BorderSide(color: tokens.color.hairline),
            textStyle: tokens.text.row,
          ),
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: ShioriSpace.s8,
            children: [
              const Icon(Symbols.timer_rounded, size: 20),
              Text(l10n.ask_model_seconds('$now')),
              Icon(
                Symbols.expand_more_rounded,
                size: 20,
                color: tokens.color.fgMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A bar for how fast a model answered, longer for sooner, and one for how
/// good it is.
class _Bars extends StatelessWidget {
  const _Bars({this.seconds, this.slow = false, this.rating});

  final double? seconds;
  final bool slow;
  final ModelRating? rating;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.shiori.color;
    final style = context.shiori.text.meta.copyWith(color: c.fgMuted);
    // One width, so that all bars end together.
    final width = MediaQuery.textScalerOf(context).scale(76);
    Widget bar(double value, Color color, String text) => Padding(
      padding: const EdgeInsets.only(top: ShioriSpace.s4),
      child: Row(
        spacing: ShioriSpace.s12,
        children: [
          Expanded(
            child: ShioriProgressBar(value: value, height: 3, color: color),
          ),
          SizedBox(
            width: width,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(text, style: style),
            ),
          ),
        ],
      ),
    );
    return Column(
      children: [
        if (seconds case final s?)
          bar(
            8 / (8 + s),
            slow ? c.offline.foreground : c.accentInk,
            slow
                ? l10n.ask_model_over(s.round())
                : l10n.ask_model_seconds(s.toStringAsFixed(s < 10 ? 1 : 0)),
          ),
        if (rating case (:final score, :final estimated))
          bar(
            score / 100,
            c.completed.foreground,
            estimated
                ? l10n.ask_model_score_about(score)
                : l10n.ask_model_score(score),
          ),
      ],
    );
  }
}
