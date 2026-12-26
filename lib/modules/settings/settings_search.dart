import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/settings/settings_index.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// [text] folded for matching: lower case, accents and hyphens dropped, so
/// "theme" finds "Thème" and "wifi" finds "Wi-Fi".
String foldForSearch(String text) {
  const from = 'àâäáãåçéèêëíìîïñóòôöõúùûüýÿœæ';
  const to = 'aaaaaaceeeeiiiinooooouuuuyyoa';
  final lower = text.toLowerCase();
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    if (ch == '-') continue;
    final i = from.indexOf(ch);
    out.write(i < 0 ? ch : to[i]);
  }
  return out.toString();
}

/// Entries with every word of [query] in their title, other words or path,
/// those matched by name first.
List<SettingsEntry> searchSettings(
  String query,
  AppLocalizations l10n, {
  List<SettingsEntry>? entries,
}) {
  final words = foldForSearch(query)
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return const [];
  final named = <SettingsEntry>[];
  final placed = <SettingsEntry>[];
  // A group named like its first row, or like its tab, is listed once.
  final seen = <String, SettingsEntry>{};
  for (final entry in entries ?? settingsEntries()) {
    final name = foldForSearch('${entry.title(l10n)} ${entry.words}');
    final path = foldForSearch(
      [
        name,
        entry.page.title(l10n),
        ?entry.tab?.title(l10n),
        ?entry.group?.call(l10n),
      ].join(' '),
    );
    if (!words.every(path.contains)) continue;
    final key = '${entry.page.name} ${entry.tab?.name} ${entry.title(l10n)}';
    final same = seen[key];
    if (same != null) {
      if (!same.isGroup || entry.isGroup) continue;
      named.remove(same);
      placed.remove(same);
    }
    seen[key] = entry;
    (words.every(name.contains) ? named : placed).add(entry);
  }
  return [...named, ...placed];
}

/// Opens the page of [entry] with its row shown, or the row that holds it
/// back.
void openSettingsEntry(
  BuildContext context,
  WidgetRef ref,
  SettingsEntry entry,
) {
  final l10n = context.l10n;
  final unmet = entry.needs.where((n) => !n.met(ref, context)).firstOrNull;
  context.push(
    entry.route ?? entry.page.route,
    extra: unmet != null
        ? SettingsTarget(tab: unmet.tab ?? entry.tab, row: unmet.row(l10n))
        : SettingsTarget(
            tab: entry.tab,
            row: entry.whole || entry.isGroup
                ? null
                : entry.opener?.call(l10n) ?? entry.title(l10n),
            group: entry.group?.call(l10n),
          ),
  );
}

/// What [query] finds on the [pages] the hub lists.
class SettingsSearchResults extends ConsumerWidget {
  const SettingsSearchResults({
    super.key,
    required this.query,
    required this.pages,
  });

  final String query;
  final Set<SettingsPage> pages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hits = [
      for (final entry in searchSettings(query, l10n))
        if (pages.contains(entry.page) && (entry.visible?.call(ref) ?? true))
          entry,
    ];
    if (hits.isEmpty) {
      return ShioriEmptyState(
        mood: ShioriMood.searching,
        title: l10n.settings_search_none(query),
        compact: true,
      );
    }
    return ListView.builder(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: hits.length,
      itemBuilder: (context, i) => _Result(hits[i]),
    );
  }
}

class _Result extends ConsumerWidget {
  const _Result(this.entry);

  final SettingsEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unmet = entry.needs.where((n) => !n.met(ref, context)).firstOrNull;
    final title = entry.title(l10n);
    final page = entry.page.title(l10n);
    final tab = entry.tab?.title(l10n);
    final group = entry.isGroup ? null : entry.group?.call(l10n);
    final path = [
      page,
      ?(tab == page ? null : tab),
      ?(group == tab ? null : group),
    ].join(' › ');
    return ListTile(
      leading: Icon(entry.page.icon),
      title: Text(title),
      subtitle: Text(unmet == null ? path : '$path\n${unmet.note(l10n)}'),
      onTap: () => openSettingsEntry(context, ref, entry),
    );
  }
}
