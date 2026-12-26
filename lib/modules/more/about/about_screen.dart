import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/app_identity.dart';

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/more/about/providers/check_for_update.dart';
import 'package:mangayomi/modules/more/about/update_dialog.dart';
import 'package:mangayomi/modules/more/about/providers/get_package_info.dart';
import 'package:mangayomi/modules/more/about/providers/logs_state.dart';
import 'package:mangayomi/modules/settings/general/providers/memory_probe_provider.dart';
import 'package:mangayomi/modules/onboarding/providers/onboarding_state_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:path/path.dart' as path;
import 'package:share_plus/share_plus.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/utils/device_description.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final checkForUpdates = ref.watch(checkForAppUpdatesProvider);
    final enableLogs = ref.watch(logsStateProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.about)),
      body: ref
          .watch(getPackageInfoProvider)
          .when(
            data: (data) => ListView(
              padding: pageInsets(context),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: ShioriSpace.s32,
                  ),
                  child: Column(
                    spacing: ShioriSpace.s8,
                    children: [
                      Image.asset(
                        appMarkAsset,
                        color: context.shiori.color.fg,
                        fit: BoxFit.cover,
                        height: 88,
                      ),
                      Text(
                        '${l10n.version} ${appVersion(data)}',
                        style: context.shiori.caption,
                      ),
                    ],
                  ),
                ),
                ShioriSettingsGroup(
                  title: l10n.updates,
                  children: [
                    ShioriSwitchRow(
                      autofocus: isTv,
                      icon: Symbols.update_rounded,
                      title: l10n.check_for_app_updates,
                      value: checkForUpdates,
                      onChanged: (v) =>
                          ref.read(checkForAppUpdatesProvider.notifier).set(v),
                    ),
                    ShioriSettingRow(
                      icon: Symbols.system_update_rounded,
                      title: l10n.check_for_update,
                      onTap: () => _checkNow(context),
                    ),
                    ShioriSettingRow(
                      icon: Symbols.new_releases_rounded,
                      title: l10n.release_notes,
                      onTap: () => _launchInBrowser(
                        context,
                        Uri.parse(
                          'https://github.com/$appRepository/releases/tag/v${appVersion(data)}',
                        ),
                      ),
                    ),
                  ],
                ),
                ShioriSettingsGroup(
                  title: l10n.group_diagnostics,
                  children: [
                    ShioriSettingRow(
                      icon: Symbols.bug_report_rounded,
                      title: l10n.error_reports,
                      subtitle: l10n.error_reports_subtitle,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: ShioriSpace.s8,
                        children: [
                          ValueListenableBuilder<int>(
                            valueListenable: CrashReports.count,
                            builder: (_, count, _) => ShioriBadge(count),
                          ),
                          const ShioriRowArrow(),
                        ],
                      ),
                      onTap: () => context.push('/errorReports'),
                    ),
                    ShioriSwitchRow(
                      icon: Symbols.article_rounded,
                      title: l10n.logs_on,
                      value: enableLogs,
                      onChanged: (value) async {
                        ref.read(logsStateProvider.notifier).set(value);
                        if (value) {
                          await AppLogger.init();
                        } else {
                          await AppLogger.dispose();
                        }
                      },
                    ),
                    ShioriSettingRow(
                      icon: Symbols.share_rounded,
                      title: l10n.share_app_logs,
                      onTap: () => _shareLogs(context),
                    ),
                  ],
                ),
                ShioriSettingsGroup(
                  children: [
                    ShioriSettingRow(
                      icon: Symbols.gavel_rounded,
                      title: l10n.open_source_licenses,
                      subtitle: l10n.open_source_licenses_subtitle,
                      arrow: true,
                      onTap: () => context.push('/openSourceLicenses'),
                    ),
                  ],
                ),
                ShioriSettingsGroup(
                  title: l10n.advanced,
                  children: [
                    ShioriSwitchRow(
                      title: l10n.memory_overlay,
                      subtitle: l10n.memory_overlay_subtitle,
                      value: ref.watch(memoryOverlayVisibleProvider),
                      onChanged: (v) => ref
                          .read(memoryOverlayVisibleProvider.notifier)
                          .set(v),
                    ),
                    // The only way back to the first-run screen, which debug builds skip.
                    ShioriSettingRow(
                      title: l10n.onboarding_replay,
                      subtitle: l10n.onboarding_replay_subtitle,
                      onTap: () => ref
                          .read(onboardingCompletedStateProvider.notifier)
                          .showAgain(),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'GitHub',
                      onPressed: () => _launchInBrowser(
                        context,
                        Uri.parse('https://github.com/$appRepository'),
                      ),
                      icon: const ImageIcon(AssetImage('assets/github.png')),
                    ),
                  ],
                ),
                const SizedBox(height: ShioriSpace.s24),
              ],
            ),
            error: (error, stackTrace) => ErrorState(detail: error),
            loading: () => const ShioriLoading(),
          ),
    );
  }

  Future<void> _checkNow(BuildContext context) async {
    final l10n = context.l10n;
    botToast(l10n.searching_for_updates, second: 2);
    try {
      final updateInfo = await performManualUpdateCheck();
      if (updateInfo == null) {
        botToast(l10n.no_new_updates_available, second: 2);
        return;
      }
      botToast(l10n.new_update_available, second: 2);
      await Future.delayed(const Duration(seconds: 1));
      if (context.mounted) {
        showUpdateDialog(context, updateInfo);
      }
    } catch (e) {
      botToast(
        l10n.update_check_failed(errorToastMessage(e, maxLength: 120)),
        second: 4,
      );
    }
  }

  Future<void> _shareLogs(BuildContext context) async {
    final noLogs = context.l10n.no_app_logs;
    final directory = await StorageProvider().getDefaultDirectory();
    final file = File(path.join(directory!.path, 'logs.txt'));
    if (!await file.exists()) {
      botToast(noLogs);
      return;
    }
    if (!context.mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    await shareOrCopy(
      ShareParams(
        files: [XFile(file.path)],
        text: 'logs.txt',
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}

Future<void> _launchInBrowser(BuildContext context, Uri url) async {
  final message = context.l10n.could_not_launch_url(url.toString());
  if (!await ExternalBrowser.open(url.toString())) botToast(message);
}
