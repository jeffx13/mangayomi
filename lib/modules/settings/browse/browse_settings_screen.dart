import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/source_management_tiles.dart';
import 'package:mangayomi/modules/settings/browse/network_settings.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/modules/browse/widgets/extension_server_warning_banner.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

class SourcesSettingsScreen extends ConsumerWidget {
  const SourcesSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onlyIncludePinnedSource = ref.watch(
      onlyIncludePinnedSourceStateProvider,
    );
    final showNSFW = ref.watch(showNSFWStateProvider);
    final checkForExtensionUpdates = ref.watch(
      checkForExtensionsUpdateStateProvider,
    );
    final autoUpdateExtensions = ref.watch(autoUpdateExtensionsStateProvider);
    final developerMode = ref.watch(developerModeStateProvider);
    final animeOnly = ref.watch(animeOnlyTvModeProvider);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sources)),
      body: ListView(
        padding: pageInsets(context),
        children: [
          // The switch that lifts every TV-only gate.
          if (isTv)
            ShioriSettingsGroup(
              children: [
                ShioriSwitchRow(
                  autofocus: true,
                  title: l10n.anime_only_beta,
                  subtitle: l10n.anime_only_beta_subtitle,
                  value: animeOnly,
                  onChanged: (v) =>
                      ref.read(animeOnlyTvModeProvider.notifier).set(v),
                ),
              ],
            ),
          ShioriSettingsGroup(
            title: l10n.extensions,
            children: [
              const ExtensionServerWarningBanner(),
              if (!isAndroid && mihonRuntimeAvailable)
                ShioriSettingRow(
                  title: l10n.android_proxy_server_mihon,
                  subtitle: l10n.android_proxy_server_mihon_description,
                  arrow: true,
                  onTap: () => context.push('/extensionServer'),
                ),
              ShioriSettingRow(
                title: l10n.manage_repositories,
                subtitle: l10n.repositories_note,
                arrow: true,
                onTap: () => context.push('/SourceRepositories'),
              ),
              ShioriSettingRow(
                title: l10n.source_check_title,
                subtitle: l10n.source_check_subtitle,
                arrow: true,
                onTap: () => context.push('/sourceCheck'),
              ),
              ShioriSwitchRow(
                title: l10n.check_for_extension_updates,
                subtitle: l10n.check_for_extension_updates_subtitle,
                value: checkForExtensionUpdates,
                onChanged: (v) => ref
                    .read(checkForExtensionsUpdateStateProvider.notifier)
                    .set(v),
              ),
              if (checkForExtensionUpdates)
                ShioriSwitchRow(
                  title: l10n.auto_extensions_updates,
                  value: autoUpdateExtensions,
                  onChanged: (v) => ref
                      .read(autoUpdateExtensionsStateProvider.notifier)
                      .set(v),
                ),
              ShioriSwitchRow(
                title: l10n.developer_mode,
                subtitle: l10n.developer_mode_subtitle,
                value: developerMode,
                onChanged: (v) =>
                    ref.read(developerModeStateProvider.notifier).set(v),
              ),
            ],
          ),
          ShioriSettingsGroup(
            title: l10n.global_search,
            children: [
              ShioriSwitchRow(
                title: l10n.only_include_pinned_sources,
                value: onlyIncludePinnedSource,
                onChanged: (v) => ref
                    .read(onlyIncludePinnedSourceStateProvider.notifier)
                    .set(v),
              ),
            ],
          ),
          ShioriSettingsGroup(
            title: l10n.nsfw_sources,
            footer: l10n.nsfw_sources_info,
            children: [
              ShioriSwitchRow(
                title: l10n.nsfw_sources_show,
                value: showNSFW,
                onChanged: (v) =>
                    ref.read(showNSFWStateProvider.notifier).set(v),
              ),
            ],
          ),
          ShioriSettingsGroup(
            title: l10n.group_library_maintenance,
            children: const [
              SourcelessTitlesTile(),
              MergeDuplicateMangaTile(),
              DeleteSourceTile(),
            ],
          ),
          const NetworkSettings(),
          // It deletes, so it sits apart; removing series is under Downloads.
          ShioriSettingsGroup(
            title: l10n.group_cleanup,
            children: [
              ShioriSettingRow(
                icon: Symbols.delete_sweep_rounded,
                title: l10n.clear_all_sources,
                subtitle: l10n.clear_all_sources_msg,
                destructive: true,
                onTap: () => _clearAllSources(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> _clearAllSources(BuildContext context) async {
  final l10n = context.l10n;
  final confirmed = await showShioriConfirm(
    context,
    title: l10n.clear_all_sources,
    message: l10n.clear_all_sources_confirm,
    confirmLabel: l10n.clear_all,
    destructive: true,
  );
  if (!confirmed) return;
  await sourceRepository.clearAll();
  botToast(l10n.sources_cleared);
}
