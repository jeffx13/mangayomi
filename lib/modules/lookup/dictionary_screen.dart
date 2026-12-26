// Any word looked up, without a page it stands on.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mangayomi/models/looked_up_word.dart';
import 'package:mangayomi/modules/lookup/book_lookup.dart';
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/lookup/dictionaries_screen.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/own_dictionaries.dart';
import 'package:mangayomi/modules/more/vocabulary/review.dart'
    show calendarDays;
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/today_provider.dart';
import 'package:mangayomi/repositories/lookup_history_repository.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final _field = TextEditingController();
  final _focus = FocusNode();

  /// Null while the field waits for a word.
  BookLookup? _lookup;

  @override
  void initState() {
    super.initState();
    unawaited(ownDictionaries.load());
  }

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _open(String word) {
    final term = lookupTerm(word);
    _field.text = word.trim();
    _focus.unfocus();
    setState(() => _lookup = term.isEmpty ? null : BookLookup.typed(term));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lookup = _lookup;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.book_dictionary),
        actions: [
          IconButton(
            tooltip: l10n.book_dictionaries,
            icon: const Icon(Symbols.tune_rounded),
            onPressed: () => openDictionaries(
              context,
              lookup == null ? 'en' : dictionaryGroup(lookup.lang, lookup.term),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpace.s16,
              ShioriSpace.s4,
              ShioriSpace.s16,
              ShioriSpace.s8,
            ),
            child: ShioriSearchField(
              hint: l10n.dictionary_look_up,
              controller: _field,
              focusNode: _focus,
              onSubmitted: _open,
              // The answer is of the word as it was sent.
              onChanged: (text) {
                if (text.isEmpty) setState(() => _lookup = null);
              },
            ),
          ),
          Expanded(
            child: lookup == null
                ? _History(onOpen: _open)
                : BookLookupCard.onPage(lookup: lookup),
          ),
        ],
      ),
    );
  }
}

/// What was looked up lately, anywhere in the app.
class _History extends ConsumerStatefulWidget {
  const _History({required this.onOpen});

  final ValueChanged<String> onOpen;

  @override
  ConsumerState<_History> createState() => _HistoryState();
}

class _HistoryState extends ConsumerState<_History> {
  static const _page = 40;

  /// How many are read, more as the list comes to its end.
  int _limit = _page;
  late Stream<List<LookedUpWord>> _words = lookupHistoryRepository.watch(
    _limit,
  );

  /// Taken off while Undo can bring them back: all up to a time, or one word.
  int _cleared = 0;
  final _removed = <int, int>{};

  void _more() {
    if (!mounted) return;
    setState(() => _words = lookupHistoryRepository.watch(_limit += _page));
  }

  void _clear() {
    final (before, now) = (_cleared, DateTime.now().millisecondsSinceEpoch);
    final history = lookupHistoryRepository;
    setState(() => _cleared = now);
    toastWithUndo(
      context.l10n.dictionary_cleared,
      act: () => unawaited(history.remove(until: now)),
      undo: () {
        if (mounted) setState(() => _cleared = before);
      },
    );
  }

  void _remove(LookedUpWord word) {
    final (id, at) = (word.id!, word.at);
    final history = lookupHistoryRepository;
    setState(() => _removed[id] = at);
    toastWithUndo(
      context.l10n.dictionary_removed(word.word),
      act: () => unawaited(history.remove(until: at, id: id)),
      undo: () {
        if (mounted) setState(() => _removed.remove(id));
      },
    );
  }

  String _when(BuildContext context, DateTime today, int at) {
    final time = DateTime.fromMillisecondsSinceEpoch(at);
    final locale = dateLocale(context);
    return switch (calendarDays(time, today)) {
      <= 0 => timeOfDay(context, time),
      1 => context.l10n.yesterday,
      < 7 => DateFormat.EEEE(locale).format(time),
      < 300 => DateFormat.MMMd(locale).format(time),
      _ => DateFormat.yMMMd(locale).format(time),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    return StreamBuilder(
      stream: _words,
      builder: (context, read) {
        final all = read.data;
        if (all == null) return const SizedBox.shrink();
        final words = [
          for (final w in all)
            if (w.at > _cleared && (_removed[w.id] ?? -1) < w.at) w,
        ];
        if (words.isEmpty) {
          return ShioriEmptyState(
            mood: ShioriMood.smiling,
            title: l10n.dictionary_recent_none,
          );
        }
        return ListView.builder(
          padding: pageBottomInsets(context),
          itemCount: words.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return ShioriSectionHeader(
                title: l10n.dictionary_recent,
                overline: true,
                actionLabel: l10n.clear,
                onAction: _clear,
              );
            }
            if (i == words.length && all.length == _limit) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (all.length == _limit) _more();
              });
            }
            final w = words[i - 1];
            return ShioriListRow(
              key: ValueKey(w.id),
              title: w.word,
              subtitle: w.meaning.isEmpty ? null : w.meaning,
              trailing: Text(
                _when(context, today, w.at),
                style: context.shiori.caption,
              ),
              onTap: () => widget.onOpen(w.word),
              onLongPress: () => _remove(w),
              onSecondaryTap: () => _remove(w),
            );
          },
        );
      },
    );
  }
}
