import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/settings/browse/add_repository_dialog.dart';
import 'package:mangayomi/modules/browse/sources/widgets/source_list_tile.dart';
import 'package:mangayomi/modules/widgets/refresh_action.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/extension_update.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/fetch_item_sources.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/services/external_browser.dart';

/// By index URL: the sources a repository lists, and the updates it has for
/// the installed ones.
final repoSourceCountsProvider =
    StreamProvider.family<Map<String?, ({int sources, int updates})>, ItemType>(
      (ref, itemType) {
        return sourceRepository.watchByItemType(itemType).map((sources) {
          final counts = <String?, ({int sources, int updates})>{};
          void count(String? url, {int sources = 0, int updates = 0}) {
            final old = counts[url] ?? (sources: 0, updates: 0);
            counts[url] = (
              sources: old.sources + sources,
              updates: old.updates + updates,
            );
          }

          for (final source in sources) {
            count(source.repo?.jsonUrl, sources: 1);
            if (hasUpdate(source)) {
              count((source.updateRepo ?? source.repo)?.jsonUrl, updates: 1);
            }
          }
          return counts;
        });
      },
    );

/// Every repository added, whatever it brings: one address serves manga, anime
/// and novels.
class SourceRepositories extends ConsumerStatefulWidget {
  const SourceRepositories({super.key});

  @override
  ConsumerState<SourceRepositories> createState() => _SourceRepositoriesState();
}

class _SourceRepositoriesState extends ConsumerState<SourceRepositories> {
  Future<void> _launchInBrowser(Uri url) async {
    if (!await ExternalBrowser.open(url.toString()) && mounted) {
      botToast(context.l10n.could_not_launch_url(url.toString()));
    }
  }

  String _name(Repo repo) {
    if (repo.name != null &&
        repo.name!.isNotEmpty &&
        !repo.name!.endsWith('.json')) {
      return repo.name!;
    }
    if (repo.jsonUrl == null) return context.l10n.invalid_repo_source;
    return repo.jsonUrl!
            .replaceAll(RegExp(r'/[^/]+\.json$'), '')
            .split('/')
            .where((s) => s.isNotEmpty)
            .lastOrNull ??
        repo.jsonUrl!;
  }

  Future<void> _refresh() => Future.wait([
    for (final type in ItemType.values)
      () {
        final sources = fetchItemSourcesListProvider(
          id: null,
          reFresh: true,
          itemType: type,
        );
        ref.invalidate(sources);
        return ref.read(sources.future);
      }(),
  ]);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repositories = ref.watch(allRepositoriesProvider);
    final counts = {
      for (final type in ItemType.values)
        type:
            ref.watch(repoSourceCountsProvider(type)).asData?.value ?? const {},
    };
    final unanswered = ref.watch(unansweredReposProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.manage_repositories),
        actions: [
          // Nothing at all on a phone: iOS counts an empty one and shifts the title.
          if (isDesktop || isTv) RefreshAction(onRefresh: _refresh),
          IconButton(
            tooltip: l10n.add_extensions_repo,
            onPressed: () => showAddRepoDialog(context, ref),
            icon: const Icon(Symbols.add_rounded),
          ),
        ],
      ),
      body: repositories.isEmpty
          ? ShioriEmptyState(
              mood: ShioriMood.smiling,
              title: l10n.empty_extensions_repo,
              message: l10n.repositories_note,
              actionLabel: l10n.add_extensions_repo,
              onAction: () => showAddRepoDialog(context, ref),
            )
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: pageInsets(context),
                children: [
                  for (final repo in repositories)
                    _row(
                      repo,
                      counts,
                      answered: !unanswered.contains(repo.jsonUrl),
                    ),
                  const Divider(
                    indent: ShioriSpace.s16,
                    endIndent: ShioriSpace.s16,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ShioriSpace.s16,
                      vertical: ShioriSpace.s8,
                    ),
                    child: Text(
                      l10n.repositories_note,
                      style: context.shiori.caption,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  /// What the repository brings: "Anime 21 · Manga 3 · 1 update".
  String _brings(
    Repo repo,
    Map<ItemType, Map<String?, ({int sources, int updates})>> counts,
  ) {
    final l10n = context.l10n;
    var updates = 0;
    final kinds = <(ItemType, int)>[];
    for (final MapEntry(key: type, value: byUrl) in counts.entries) {
      var sources = 0;
      for (final MapEntry(key: url, value: count) in byUrl.entries) {
        if (!isSameRepo(Repo(jsonUrl: url), repo)) continue;
        sources += count.sources;
        updates += count.updates;
      }
      if (sources > 0) kinds.add((type, sources));
    }
    kinds.sort((a, b) => b.$2.compareTo(a.$2));
    return [
      for (final (type, count) in kinds) '${type.localized(l10n)} $count',
      if (kinds.isEmpty) l10n.n_sources(0),
      if (updates > 0) l10n.n_updates(updates),
    ].join(' · ');
  }

  Widget _row(
    Repo repo,
    Map<ItemType, Map<String?, ({int sources, int updates})>> counts, {
    required bool answered,
  }) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    // A hidden repository's sources are left out of Browse.
    final isHidden = repo.hidden ?? false;
    final meta = tokens.text.meta.copyWith(color: tokens.color.fgMuted);
    return ListTile(
      // The tile stands beside the name, not beside the middle of three lines.
      titleAlignment: ListTileTitleAlignment.top,
      contentPadding: const EdgeInsetsDirectional.fromSTEB(
        ShioriSpace.s16,
        ShioriSpace.s8,
        ShioriSpace.s4,
        ShioriSpace.s8,
      ),
      leading: const SourceIcon(
        key: Key('repository-icon'),
        iconUrl: null,
        fallback: Symbols.inventory_2_rounded,
      ),
      title: Text(
        _name(repo),
        style: tokens.text.row.copyWith(
          fontWeight: FontWeight.w700,
          color: isHidden ? tokens.color.fgMuted : tokens.color.fg,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: ShioriSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: ShioriSpace.s4,
          children: [
            Text(
              (repo.jsonUrl ?? '').replaceFirst(RegExp(r'^https?://'), ''),
              // An address reads and is cut from the left, in Arabic too.
              textDirection: TextDirection.ltr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: meta,
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: _brings(repo, counts)),
                  if (!answered)
                    TextSpan(
                      text: ' · ${l10n.repository_not_answering}',
                      style: TextStyle(color: tokens.color.error.foreground),
                    ),
                ],
              ),
              style: meta.copyWith(
                color: isHidden ? tokens.color.fgMuted : tokens.color.fg,
              ),
            ),
          ],
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isHidden)
            IconButton(
              tooltip: l10n.show_repository,
              onPressed: () => _setHidden(repo, false),
              icon: const Icon(Symbols.visibility_off_rounded),
            ),
          ShioriMenuButton(
            tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
            items: [
              ShioriMenuItem(
                label: isHidden ? l10n.show_repository : l10n.hide_repository,
                icon: isHidden
                    ? Symbols.visibility_rounded
                    : Symbols.visibility_off_rounded,
                onSelected: () => _setHidden(repo, !isHidden),
              ),
              if (repo.website != null)
                ShioriMenuItem(
                  label: l10n.open_in_browser,
                  icon: Symbols.open_in_new_rounded,
                  onSelected: () => _launchInBrowser(Uri.parse(repo.website!)),
                ),
              if (repo.jsonUrl != null)
                ShioriMenuItem(
                  label: MaterialLocalizations.of(context).copyButtonLabel,
                  icon: Symbols.content_copy_rounded,
                  onSelected: () =>
                      Clipboard.setData(ClipboardData(text: repo.jsonUrl!)),
                ),
              null,
              ShioriMenuItem(
                label: MaterialLocalizations.of(context).deleteButtonTooltip,
                icon: Symbols.delete_rounded,
                destructive: true,
                onSelected: () => _removeRepo(repo),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Hides or shows [repo] in every library that lists it.
  void _setHidden(Repo repo, bool hidden) {
    for (final type in ItemType.values) {
      final provider = extensionsRepoStateProvider(type);
      if (ref.read(provider).any((r) => isSameRepo(r, repo))) {
        ref.read(provider.notifier).setVisibility(repo, hidden);
      }
    }
  }

  /// Drops a removed repository's sources that were never installed, matching
  /// with [isSameRepo]: addresses differ in a slash or a capital.
  Future<void> _removeOrphanSources(Repo removedRepo, ItemType type) async {
    if (removedRepo.jsonUrl == null) return;
    final orphanIds = sourceRepository
        .getByItemType(type)
        .where(
          (s) =>
              isSameRepo(s.repo, removedRepo) &&
              (s.sourceCode?.isEmpty ?? true),
        )
        .map((s) => s.id!)
        .toList();
    if (orphanIds.isNotEmpty) {
      await sourceRepository.deleteAll(orphanIds);
    }
  }

  Future<void> _removeRepo(Repo removedRepo) async {
    final l10n = context.l10n;
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.remove_extensions_repo,
      message: _name(removedRepo),
      confirmLabel: l10n.remove,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    // Every list at once, so none still has it while another is written.
    await Future.wait([
      for (final type in ItemType.values)
        if (ref
            .read(extensionsRepoStateProvider(type))
            .any((r) => isSameRepo(r, removedRepo)))
          ref
              .read(extensionsRepoStateProvider(type).notifier)
              .set(
                ref
                    .read(extensionsRepoStateProvider(type))
                    .where((r) => !isSameRepo(r, removedRepo))
                    .toList(),
              ),
    ]);
    for (final type in ItemType.values) {
      await _removeOrphanSources(removedRepo, type);
    }
  }
}
