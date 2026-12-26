import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/browse/global_search/no_sources_reason.dart';
import 'package:mangayomi/modules/widgets/custom_sliver_grouped_list_view.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/modules/browse/sources/widgets/source_list_tile.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/modules/browse/widgets/extension_server_warning_banner.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:go_router/go_router.dart';

final getSourcesStreamProvider = StreamProvider.family<List<Source>, ItemType>((
  ref,
  itemType,
) {
  return sourceRepository.watchAddedAndActiveByItemType(itemType);
});

class SourcesScreen extends ConsumerStatefulWidget {
  /// Where the empty list leads: this kind's extensions.
  final VoidCallback onShowExtensions;
  final ItemType itemType;
  const SourcesScreen({
    required this.onShowExtensions,
    required this.itemType,
    super.key,
  });

  @override
  ConsumerState<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends ConsumerState<SourcesScreen> {
  final controller = ScrollController();

  // Stable focus nodes per source id (source / Latest / Pin buttons) so d-pad
  // focus follows a source when pinning moves it to another group.
  final Map<int, FocusNode> _srcNodes = {};
  final Map<int, FocusNode> _latestNodes = {};
  final Map<int, FocusNode> _pinNodes = {};

  FocusNode _node(Map<int, FocusNode> m, int? id) =>
      m.putIfAbsent(id ?? -1, () => FocusNode());

  /// [shareNodes] keys the focus nodes by source, so focus follows it when pinned;
  /// Last used shows it twice, and a node attaches to one widget.
  Widget _row(Source source, {bool shareNodes = true}) {
    if (isTv) {
      return TvSourceRow(
        source: source,
        itemType: widget.itemType,
        sourceNode: shareNodes ? _node(_srcNodes, source.id) : null,
        latestNode: shareNodes ? _node(_latestNodes, source.id) : null,
        pinNode: shareNodes ? _node(_pinNodes, source.id) : null,
      );
    }
    return SourceListTile(source: source, itemType: widget.itemType);
  }

  /// Heads what lies on this device.
  Widget _onDevice() => ShioriSectionHeader(
    title: context.l10n.sources_on_device(deviceWord(context)),
    overline: true,
  );

  @override
  void dispose() {
    for (final n in [
      ..._srcNodes.values,
      ..._latestNodes.values,
      ..._pinNodes.values,
    ]) {
      n.dispose();
    }
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final sourcesStream = ref.watch(getSourcesStreamProvider(widget.itemType));
    final tvHorizontalInset = tvHorizontalSafeInset(context);

    return Padding(
      padding: EdgeInsets.only(
        // The TV's pills are above; elsewhere the headings bring their room.
        top: isTv ? ShioriSpace.s12 : 0,
        left: tvHorizontalInset,
        right: tvHorizontalInset,
      ),
      child: sourcesStream.when(
        data: (snapshotData) {
          final showNSFW = ref.watch(showNSFWStateProvider);
          final runnable = snapshotData.where(sourceRunsHere).toList();
          final sources = runnable
              .where((e) => showNSFW || !(e.isNsfw ?? false))
              .toList();
          if (sources.isEmpty) {
            final allNsfw =
                noSourcesReason(
                  installed: runnable.length,
                  pinnedOnly: false,
                ) ==
                NoSourcesReason.allNsfw;
            return ListView(
              children: [
                const ExtensionServerWarningBanner(),
                ShioriEmptyState(
                  mood: ShioriMood.smiling,
                  title: allNsfw
                      ? l10n.global_search_all_nsfw
                      : l10n.no_sources_installed,
                  message: allNsfw ? l10n.global_search_all_nsfw_hint : null,
                  compact: true,
                  actionLabel: allNsfw ? l10n.settings : l10n.show_extensions,
                  onAction: allNsfw
                      ? () => context.push(SettingsPage.sources.route)
                      : widget.onShowExtensions,
                ),
                _onDevice(),
                SourceListTile(
                  source: Source(
                    name: "local",
                    lang: "",
                    itemType: widget.itemType,
                  ),
                  itemType: widget.itemType,
                ),
              ],
            );
          }
          final lastUsedEntries = sources.where((e) => e.lastUsed!).toList();
          final isPinnedEntries = sources.where((e) => e.isPinned!).toList();
          final allEntriesWithoutIspinned = sources
              .where((element) => !element.isPinned!)
              .toList();
          final showWarning = sources
              .where((e) => e.sourceCodeLanguage == SourceCodeLanguage.mihon)
              .isNotEmpty;
          return Scrollbar(
            interactive: true,
            controller: controller,
            // iOS draws its own, thin until it is held.
            thickness: isIOS ? null : 12,
            radius: const Radius.circular(ShioriShape.card),
            child: CustomScrollView(
              controller: controller,
              slivers: [
                if (showWarning)
                  const SliverToBoxAdapter(
                    child: ExtensionServerWarningBanner(),
                  ),
                CustomSliverGroupedListView<Source, String>(
                  elements: lastUsedEntries,
                  groupBy: (element) => "",
                  groupSeparatorBuilder: (String groupByValue) =>
                      ShioriSectionHeader(
                        title: l10n.last_used,
                        overline: true,
                      ),
                  itemBuilder: (context, Source element) {
                    return _row(element, shareNodes: false);
                  },
                  groupComparator: (group1, group2) => group1.compareTo(group2),
                  itemComparator: compareSourceNames,
                  order: GroupedListOrder.ASC,
                ),
                CustomSliverGroupedListView<Source, String>(
                  elements: isPinnedEntries,
                  groupBy: (element) => "",
                  groupSeparatorBuilder: (String groupByValue) =>
                      ShioriSectionHeader(title: l10n.pinned, overline: true),
                  itemBuilder: (context, Source element) {
                    return _row(element);
                  },
                  groupComparator: (group1, group2) => group1.compareTo(group2),
                  itemComparator: compareSourceNames,
                  order: GroupedListOrder.ASC,
                ),
                CustomSliverGroupedListView<Source, String>(
                  elements: allEntriesWithoutIspinned,
                  groupBy: (element) =>
                      languageName(context, element.lang!.toLowerCase()),
                  groupSeparatorBuilder: (String groupByValue) =>
                      ShioriSectionHeader(title: groupByValue, overline: true),
                  itemBuilder: (context, Source element) {
                    return _row(element);
                  },
                  groupComparator: (group1, group2) => group1.compareTo(group2),
                  itemComparator: compareSourceNames,
                  order: GroupedListOrder.ASC,
                ),
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      _onDevice(),
                      SourceListTile(
                        source: Source(
                          name: "local",
                          lang: "",
                          itemType: widget.itemType,
                        ),
                        itemType: widget.itemType,
                      ),
                    ],
                  ),
                ),
                // Room after the list, not padding, so rows scroll under the translucent bar.
                SliverToBoxAdapter(
                  child: SizedBox(height: pageBottomInsets(context).bottom),
                ),
              ],
            ),
          );
        },
        error: (error, _) => ErrorState(
          detail: error,
          onRetry: () =>
              ref.invalidate(getSourcesStreamProvider(widget.itemType)),
        ),
        loading: () => const ShioriLoading(),
      ),
    );
  }
}
