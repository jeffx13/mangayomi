import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/extension_server_install.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:shiori/shiori.dart';

class ExtensionServerActionsGroup extends StatelessWidget {
  const ExtensionServerActionsGroup(this.install, {super.key});

  final ExtensionServerInstall install;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final isInstalled = install.isInstalled;
    final update = install.hasUpdate;
    final busy = install.isDownloading;
    final total = install.totalBytes;
    final received = install.receivedBytes;
    final installed = install.installedVersion;
    final latest = install.latestVersion;

    return ShioriSettingsGroup(
      title: l10n.mihon_proxy_server,
      children: [
        ShioriSettingRow(
          icon: Symbols.folder_open_rounded,
          title: l10n.install_location,
          value: install.directory.isEmpty
              ? l10n.not_configured
              : install.directory,
          onTap: busy ? null : () => install.chooseDirectory(l10n),
        ),
        ShioriSettingRow(
          icon: install.isChecking
              ? Symbols.sync_rounded
              : (isInstalled
                    ? Symbols.check_circle_rounded
                    : Symbols.error_rounded),
          title: install.isChecking
              ? l10n.checking_files
              : (isInstalled ? l10n.files_installed : l10n.files_missing),
          value: [
            if (installed.isNotEmpty) installed,
            if (latest.isNotEmpty && latest != installed) '→ $latest',
          ].join(' '),
          onTap: busy ? null : () => install.refresh(l10n),
          trailing: ShioriButton(
            onPressed: install.canDownloadOrUpdate
                ? () => install.downloadOrUpdate(l10n)
                : null,
            icon: !isInstalled
                ? Symbols.download_rounded
                : update
                ? Symbols.system_update_alt_rounded
                : Symbols.check_circle_rounded,
            label: !isInstalled
                ? l10n.download
                : (update ? l10n.update_files : l10n.up_to_date),
          ),
        ),
        if (busy)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpace.s16,
              ShioriSpace.s4,
              ShioriSpace.s16,
              ShioriSpace.s12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ShioriSpace.s8,
              children: [
                ShioriProgressBar(value: total > 0 ? received / total : null),
                Text(
                  total > 0
                      ? '${received.formattedFileSize()} / ${total.formattedFileSize()}'
                      : l10n.preparing_download,
                  style: tokens.caption,
                ),
              ],
            ),
          ),
        ShioriSettingRow(
          icon: Symbols.link_rounded,
          title: l10n.detect_files_in_selected_folder,
          enabled: !busy && install.directory.isNotEmpty,
          onTap: () => install.useExisting(l10n),
        ),
      ],
    );
  }
}
