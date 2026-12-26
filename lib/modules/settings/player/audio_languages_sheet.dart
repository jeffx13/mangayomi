import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/widgets/row_handle.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_audio_state_provider.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The languages sound is taken in, the first one first: picked by name and
/// put in order. Stored as mpv's `alang` takes them.
Future<void> showAudioLanguagesSheet(BuildContext context) =>
    showShioriSheet<void>(
      context,
      title: context.l10n.audio_preferred_languages,
      scrollable: false,
      builder: (_) => const _AudioLanguages(),
    );

/// One name for each code a person can pick.
final _offered = () {
  final names = {
    for (final MapEntry(key: name, value: code) in languagesMap.entries)
      if (code != 'all' && code != 'es-la') code: name,
  };
  return [for (final code in names.keys) (code: code, name: names[code]!)];
}();

/// The name of a language by its code, also by one typed as three letters.
String audioLanguageName(String code) =>
    _offered
        .where((o) => audioTrackLanguagesMatch(code.toLowerCase(), o.code))
        .firstOrNull
        ?.name ??
    completeLanguageName(code);

class _AudioLanguages extends ConsumerStatefulWidget {
  const _AudioLanguages();

  @override
  ConsumerState<_AudioLanguages> createState() => _AudioLanguagesState();
}

class _AudioLanguagesState extends ConsumerState<_AudioLanguages> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _set(List<String> codes) =>
      ref.read(audioPreferredLangStateProvider.notifier).set(codes.join(','));

  void _move(List<String> codes, int from, int to) =>
      _set([...codes]..insert(to, codes.removeAt(from)));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final chosen = [
      for (final code in ref.watch(audioPreferredLangStateProvider).split(','))
        if (code.trim().isNotEmpty) code.trim(),
    ];
    final typed = _search.text.trim().toLowerCase();
    final others = [
      for (final (:code, :name) in _offered)
        // A code typed as three letters is the same language.
        if (!audioLanguagesOf(chosen.join(','))
                .any((c) => c == code || audioTrackLanguagesMatch(c, code)) &&
            (name.toLowerCase().contains(typed) ||
                completeLanguageNameEnglish(code)
                    .toLowerCase()
                    .contains(typed)))
          (code: code, name: name),
    ];
    return CustomScrollView(
      shrinkWrap: true,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
          sliver: SliverToBoxAdapter(
            child: Text(l10n.audio_languages_help, style: tokens.caption),
          ),
        ),
        SliverReorderableList(
          itemCount: chosen.length,
          onReorderItem: (from, to) => _move([...chosen], from, to),
          itemBuilder: (context, i) => Material(
            key: ValueKey(chosen[i]),
            type: MaterialType.transparency,
            child: Row(
              children: [
                if (!isTv) RowHandle(i),
                Expanded(
                  child: ListTile(title: Text(audioLanguageName(chosen[i]))),
                ),
                // A remote has nothing to drag with.
                if (isTv && i > 0)
                  IconButton(
                    tooltip: WidgetsLocalizations.of(context).reorderItemUp,
                    icon: const Icon(Symbols.keyboard_arrow_up_rounded),
                    onPressed: () => _move([...chosen], i, i - 1),
                  ),
                IconButton(
                  tooltip: l10n.remove,
                  icon: const Icon(Symbols.close_rounded),
                  onPressed: () => _set([...chosen]..removeAt(i)),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(ShioriSpace.s16),
          sliver: SliverToBoxAdapter(
            child: ShioriSearchField(
              hint: l10n.search,
              controller: _search,
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
        SliverList.builder(
          itemCount: others.length,
          itemBuilder: (context, i) => ListTile(
            key: ValueKey(others[i].code),
            autofocus: isTv && chosen.isEmpty && i == 0,
            leading: const Icon(Symbols.add_rounded),
            title: Text(others[i].name),
            onTap: () => _set([...chosen, others[i].code]),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + ShioriSpace.s8,
          ),
        ),
      ],
    );
  }
}
