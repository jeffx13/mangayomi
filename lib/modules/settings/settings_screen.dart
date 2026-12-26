import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/settings/changed_lately.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/modules/settings/settings_search.dart';
import 'package:mangayomi/modules/more/widgets/list_tile_widget.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The hub: a search field over the pages of Settings.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _query = TextEditingController();
  final _field = FocusNode();

  @override
  void dispose() {
    _query.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A hidden library takes its settings with it; a TV keeps the player.
    final animeOnly = ref.watch(animeOnlyTvModeProvider);
    final hidden = ref.watch(hideItemsStateProvider);
    final groups = [
      (l10n.group_app, [SettingsPage.appearance, SettingsPage.library]),
      (
        l10n.group_reading_watching,
        [
          if (!animeOnly && !hidden.contains('/MangaLibrary'))
            SettingsPage.mangaReader,
          if (!animeOnly && !hidden.contains('/NovelLibrary'))
            SettingsPage.novelReader,
          if (!hidden.contains('/AnimeLibrary')) SettingsPage.player,
          SettingsPage.learning,
          // Where a keyboard can be found, its keys.
          if (isDesktop) SettingsPage.keyboard,
        ],
      ),
      (
        l10n.group_files_sources,
        [
          SettingsPage.downloads,
          SettingsPage.backup,
          SettingsPage.sources,
          SettingsPage.tracking,
        ],
      ),
      (l10n.other, [if (!isLinux) SettingsPage.security, SettingsPage.about]),
    ];
    final listed = {for (final (_, pages) in groups) ...pages};
    final changed = [
      for (final entry in changedEntries(ref.watch(changedSettingsProvider)))
        if (listed.contains(entry.page) && (entry.visible?.call(ref) ?? true))
          entry,
    ];
    final page = Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s16,
              vertical: ShioriSpace.s8,
            ),
            child: ShioriSearchField(
              controller: _query,
              focusNode: _field,
              hint: l10n.search_settings,
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: _query.text.trim().isNotEmpty
                ? SettingsSearchResults(query: _query.text, pages: listed)
                : SingleChildScrollView(
                    padding: pageInsets(context),
                    child: Column(
                      children: [
                        if (changed.isNotEmpty)
                          ShioriSettingsGroup(
                            title: l10n.settings_changed_lately,
                            children: [
                              for (final entry in changed)
                                ListTileWidget(
                                  title: entry.title(l10n),
                                  subtitle: [
                                    entry.page.title(l10n),
                                    ?entry.tab?.title(l10n),
                                  ].join(' › '),
                                  icon: entry.page.icon,
                                  onTap: () =>
                                      openSettingsEntry(context, ref, entry),
                                ),
                            ],
                          ),
                        for (final (title, pages) in groups)
                          ShioriSettingsGroup(
                            title: title,
                            children: [
                              for (final page in pages)
                                ListTileWidget(
                                  autofocus:
                                      isTv && page == SettingsPage.appearance,
                                  title: page.title(l10n),
                                  subtitle: page.summary(l10n),
                                  icon: page.icon,
                                  onTap: () => context.push(page.route),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
    return PageKeys(
      find: _field.requestFocus,
      close: () {
        if (_query.text.isEmpty) return false;
        setState(_query.clear);
        return true;
      },
      child: page,
    );
  }
}
