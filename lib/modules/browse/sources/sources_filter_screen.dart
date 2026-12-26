import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/widgets/custom_sliver_grouped_list_view.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/browse/sources/widgets/source_list_tile.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/modules/browse/show_extensions.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:go_router/go_router.dart';

class SourcesFilterScreen extends ConsumerWidget {
  final ItemType itemType;
  const SourcesFilterScreen({required this.itemType, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final showNSFW = ref.watch(showNSFWStateProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sources)),
      body: Padding(
        padding: const EdgeInsets.only(top: ShioriSpace.s12)
            .add(tvOverscanHorizontalInsets(context)),
        child: StreamBuilder(
          stream: sourceRepository.watchWithCodeByItemType(itemType),
          builder: (context, snapshot) {
            final installed = snapshot.data;
            if (installed == null) return const ShioriLoading();
            final entries = installed
                .where((e) => showNSFW || !(e.isNsfw ?? false))
                .toList();
            if (entries.isNotEmpty) {
              return CustomScrollView(
                slivers: [
                  CustomSliverGroupedListView<Source, String>(
                    elements: entries,
                    groupBy: (element) => element.lang!.toLowerCase(),
                    groupSeparatorBuilder: (String groupByValue) =>
                        ShioriSwitchRow(
                          value: entries
                              .where(
                                (element) =>
                                    element.lang!.toLowerCase() ==
                                        groupByValue &&
                                    element.isActive! &&
                                    element.itemType == itemType,
                              )
                              .isNotEmpty,
                          onChanged: (val) {
                            final now = DateTime.now().millisecondsSinceEpoch;
                            final toUpdate = entries
                                .where(
                                  (source) =>
                                      source.lang!.toLowerCase() ==
                                      groupByValue,
                                )
                                .map(
                                  (source) => source
                                    ..isActive = val == true
                                    ..updatedAt = now,
                                )
                                .toList();
                            sourceRepository.putAll(toUpdate);
                          },
                          title: languageName(context, groupByValue),
                        ),
                    itemBuilder: (context, Source element) {
                      if (entries
                          .where(
                            (s) =>
                                s.lang!.toLowerCase() ==
                                    element.lang!.toLowerCase() &&
                                s.isActive! &&
                                s.itemType == itemType,
                          )
                          .isEmpty) {
                        return Container();
                      }
                      return CheckboxListTile(
                        secondary: SourceIcon(iconUrl: element.iconUrl),
                        // Hides the source from Browse and search; it stays
                        // installed, updated and able to open its titles.
                        onChanged: (bool? value) {
                          sourceRepository.save(
                            element..isActive = value ?? false,
                          );
                        },
                        value: element.isActive ?? true,
                        title: Text(element.name!),
                      );
                    },
                    groupComparator: (group1, group2) =>
                        group1.compareTo(group2),
                    itemComparator: compareSourceNames,
                    order: GroupedListOrder.ASC,
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(height: pageBottomInsets(context).bottom),
                  ),
                ],
              );
            }
            return ShioriEmptyState(
              mood: ShioriMood.smiling,
              title: installed.isEmpty
                  ? l10n.no_sources_installed
                  : l10n.global_search_all_nsfw,
              actionLabel: installed.isEmpty
                  ? l10n.show_extensions
                  : l10n.settings,
              onAction: installed.isEmpty
                  ? () => showExtensionsPage(ref, context, itemType)
                  : () => context.push(SettingsPage.sources.route),
            );
          },
        ),
      ),
    );
  }
}
