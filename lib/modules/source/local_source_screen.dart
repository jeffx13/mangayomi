import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart' show DisplayType;
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/utils/rescan_local_library.dart';
import 'package:mangayomi/modules/widgets/search_in_bar.dart';
import 'package:mangayomi/modules/source/widget/source_home_actions.dart';
import 'package:mangayomi/modules/source/providers/state_provider.dart';
import 'package:mangayomi/modules/source/widget/local_title_card.dart';
import 'package:mangayomi/modules/source/widget/mangas_card_selector.dart';
import 'package:mangayomi/modules/widgets/refresh_action.dart';
import 'package:mangayomi/modules/widgets/cover_grid_skeleton.dart';
import 'package:mangayomi/modules/widgets/gridview_widget.dart';
import 'package:mangayomi/modules/widgets/listview_widget.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/http/m_client.dart' show hasWebView;
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/local_books/local_page_rules.dart';
import 'package:mangayomi/services/local_books/local_titles.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/app_links/open_files.dart';

/// The Local page: what the folders hold for one item type, as a grid of
/// covers that is rescanned on opening and on a pull.
class LocalSourceScreen extends ConsumerStatefulWidget {
  const LocalSourceScreen({
    required this.source,
    this.isLatest = false,
    super.key,
  });

  final Source source;
  final bool isLatest;

  @override
  ConsumerState<LocalSourceScreen> createState() => _LocalSourceScreenState();
}

class _LocalSourceScreenState extends ConsumerState<LocalSourceScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  late bool _latest = widget.isLatest;
  bool _searching = false;
  String _query = '';
  String? _folder;

  ItemType get _type => widget.source.itemType;

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(localScanProvider)());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _stopSearching() => setState(() {
    _searching = false;
    _query = '';
    _controller.clear();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final displayType = ref.watch(mangaHomeDisplayTypeStateProvider);
    final titles = ref.watch(localListedProvider(_type));
    final page = Scaffold(
      appBar: AppBar(
        title: _searching ? null : WholeText(l10n.own_files),
        leading: _searching ? Container() : null,
        actions: [
          if (!_searching)
            RefreshAction(onRefresh: () => rescanLocalLibrary(ref)),
          if (_searching)
            SearchInBar(
              controller: _controller,
              onChanged: (value) => setState(() => _query = value),
              onBack: _stopSearching,
            )
          else
            IconButton(
              tooltip: MaterialLocalizations.of(context).searchFieldLabel,
              onPressed: () => setState(() => _searching = true),
              icon: Icon(
                Symbols.search_rounded,
                fill: 1,
                color: context.shiori.color.fgMuted,
              ),
            ),
          if (!isTv)
            ShioriMenuButton(
              icon: displayType == DisplayType.list
                  ? Symbols.view_list_rounded
                  : Symbols.view_module_rounded,
              tooltip: l10n.display_mode,
              items: displayModeItems(context, ref),
            ),
        ],
        bottom: PreferredSize(
          // The row and the divider under it.
          preferredSize: Size.fromHeight(selectorRowHeight(context) + 1),
          child: Column(
            children: [
              SizedBox(
                height: selectorRowHeight(context),
                width: double.infinity,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  // With each chip's own 8, they start on the page's margin.
                  padding: const EdgeInsetsDirectional.only(
                    start: ShioriSpace.s8,
                    end: ShioriSpace.s16,
                  ),
                  children: [
                    MangasCardSelector(
                      icon: Symbols.sort_by_alpha_rounded,
                      selected: !_latest,
                      text: l10n.alphabetically,
                      onPressed: () => setState(() => _latest = false),
                    ),
                    MangasCardSelector(
                      icon: Symbols.schedule_rounded,
                      selected: _latest,
                      text: l10n.latest,
                      onPressed: () => setState(() => _latest = true),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
            ],
          ),
        ),
      ),
      body: titles.when(
        loading: () => CoverGridSkeleton(
          gridSize: ref.watch(libraryGridSizeStateProvider(itemType: _type)),
        ),
        error: (error, _) => ShioriEmptyState(
          mood: ShioriMood.worried,
          title: l10n.error,
          message: '$error',
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(localTitlesProvider(_type)),
        ),
        data: (rows) => _body(context, rows, displayType),
      ),
    );
    return PageKeys(
      find: () => setState(() => _searching = true),
      close: () {
        if (!_searching) return false;
        _stopSearching();
        return true;
      },
      child: scrollsByClock(_scroll, page: page),
    );
  }

  Widget _body(BuildContext context, List<Manga> rows, DisplayType display) {
    final l10n = context.l10n;
    final report = ref.watch(localScanReportStateProvider);
    final folderNames = ref.watch(localFolderNamesProvider);
    final knownLinks = {
      for (final m in ref.watch(localTitlesProvider(_type)).value ?? <Manga>[])
        m.link ?? '',
    };
    // The chip picked, while a title is left in its folder.
    final chips = foldersWithTitles([
      for (final m in rows) m.link ?? '',
      for (final u in report.unreadable) u.title,
    ], folderNames);
    final folder = chips.contains(_folder) ? _folder : null;
    // A scan that has not run yet reports nothing: only titles then.
    final unreadable = _type == ItemType.novel
        ? unreadableToShow(
            report.unreadable,
            titleLinks: knownLinks,
            folders: folderNames.toSet(),
            folder: folder,
            query: _query,
          )
        : const <UnreadableFile>[];
    final byId = {for (final m in rows) m.id!: m};
    final order = arrangeLocalTitles(
      [
        for (final m in rows)
          (
            id: m.id!,
            name: m.name ?? '',
            link: m.link ?? '',
            lastUpdate: m.lastUpdate ?? 0,
          ),
      ],
      folder: folder,
      query: _query,
      latest: _latest,
    );
    final count = order.length + unreadable.length;
    final isComfortable = display == DisplayType.comfortableGrid;
    final gridSize = ref.watch(libraryGridSizeStateProvider(itemType: _type));

    Widget content;
    if (count == 0) {
      content = _empty(
        context,
        searching: _query.trim().isNotEmpty || folder != null,
        report: report,
      );
    } else if (display == DisplayType.list) {
      content = SuperListViewWidget(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: count,
        itemBuilder: (context, i) => i < order.length
            ? LocalTitleTile(manga: byId[order[i]]!)
            : _unreadableTile(context, unreadable[i - order.length]),
      );
    } else {
      content = GridViewWidget(
        gridSize: gridSize,
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: count,
        childAspectRatio: isComfortable ? 0.642 : 0.69,
        itemBuilder: (context, i) {
          if (i >= order.length) {
            final file = unreadable[i - order.length];
            return UnreadableCard(
              name: unreadableName(file),
              reason: file.reason,
              isComfortableGrid: isComfortable,
              onTap: () => _explain(file),
            );
          }
          return LocalTitleCard(
            key: ValueKey(order[i]),
            manga: byId[order[i]]!,
            isComfortableGrid: isComfortable,
            autofocus: isTv && i == 0 && !_searching,
          );
        },
      );
    }
    return Column(
      children: [
        if (chips.isNotEmpty)
          SizedBox(
            height: selectorRowHeight(context),
            width: double.infinity,
            child: ListView(
              scrollDirection: Axis.horizontal,
              // With each chip's own 8, they start on the page's margin.
              padding: const EdgeInsetsDirectional.only(
                start: ShioriSpace.s8,
                end: ShioriSpace.s16,
              ),
              children: [
                MangasCardSelector(
                  icon: Symbols.apps_rounded,
                  selected: folder == null,
                  text: l10n.local_folders_all,
                  onPressed: () => setState(() => _folder = null),
                ),
                for (final name in chips)
                  MangasCardSelector(
                    icon: Symbols.folder_rounded,
                    selected: folder == name,
                    text: folderLabel(l10n, name),
                    onPressed: () => setState(() => _folder = name),
                  ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => rescanLocalLibrary(ref),
            child: content,
          ),
        ),
      ],
    );
  }

  Widget _unreadableTile(BuildContext context, UnreadableFile file) => Opacity(
    opacity: 0.55,
    child: ListTile(
      onTap: () => _explain(file),
      leading: Icon(
        file.reason == UnreadableReason.notDownloaded
            ? Symbols.cloud_download_rounded
            : Symbols.error_rounded,
      ),
      title: Text(unreadableName(file), maxLines: 2),
      subtitle: Text(unreadableReasonLabel(context, file.reason)),
    ),
  );

  /// Why the page is empty, with the way forward; pulling still rescans.
  Widget _empty(
    BuildContext context, {
    required bool searching,
    required LocalScanReport report,
  }) {
    final l10n = context.l10n;
    final kind = localEmpty(
      searching: searching,
      customFolders: ref.watch(localFolderNamesProvider).length - 1,
      reports: report.folders,
    );
    final (mood, title, message, action) = switch (kind) {
      LocalEmpty.noMatch => (
        ShioriMood.searching,
        l10n.no_result,
        null,
        l10n.creator_search_all,
      ),
      LocalEmpty.cantReach => (
        ShioriMood.worried,
        l10n.local_folder_cant_reach,
        l10n.local_folders_unreachable(
          unreachableFolders(report.folders).join(', '),
        ),
        l10n.repick_folder,
      ),
      LocalEmpty.noFolder => (
        ShioriMood.smiling,
        l10n.local_empty_no_folder,
        l10n.local_empty_no_folder_msg,
        l10n.add_local_folder,
      ),
      LocalEmpty.noTitles => (
        ShioriMood.smiling,
        l10n.local_empty_no_titles,
        switch (_type) {
          ItemType.novel when !hasWebView => l10n.local_formats_novel_no_web,
          ItemType.novel => l10n.local_formats_novel,
          ItemType.anime => l10n.local_formats_anime,
          _ => l10n.local_formats_manga,
        },
        l10n.onboarding_open_files,
      ),
    };
    return LayoutBuilder(
      builder: (context, box) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: box.maxHeight,
            child: ShioriEmptyState(
              mood: mood,
              title: title,
              message: message,
              actionLabel: action,
              onAction: switch (kind) {
                LocalEmpty.noMatch => () => context.push(
                  '/globalSearch',
                  extra: (_query, _type),
                ),
                LocalEmpty.noTitles => () => pickAndOpenFiles(context, ref),
                _ => () => context.push(
                  '/downloads',
                  extra: const SettingsTarget(tab: SettingsTab.localFolders),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _explain(UnreadableFile file) {
    final l10n = context.l10n;
    final name = unreadableName(file);
    final downloading = file.reason == UnreadableReason.notDownloaded;
    final error = file.error;
    return showShioriSheet<void>(
      context,
      title: name,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.fromLTRB(
          ShioriSpace.s16,
          0,
          ShioriSpace.s16,
          ShioriSpace.s16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ShioriSpace.s16,
          children: [
            Text(
              downloading
                  ? l10n.local_book_in_icloud
                  : error == null
                  ? l10n.local_books_unreadable(name)
                  : l10n.local_book_unreadable_error(name, error),
            ),
            if (downloading)
              ShioriButton(
                label: l10n.download,
                icon: Symbols.cloud_download_rounded,
                onPressed: () {
                  Navigator.pop(sheet);
                  unawaited(
                    ref.read(downloadLocalTitleProvider(file.title).future),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
