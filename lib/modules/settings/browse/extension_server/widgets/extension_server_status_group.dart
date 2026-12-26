import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/extension_server_install.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

class ExtensionServerStatusGroup extends StatelessWidget {
  const ExtensionServerStatusGroup(this.install, {super.key});

  final ExtensionServerInstall install;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final installed = install.installedVersion;
    final latest = install.latestVersion;

    return ShioriSettingsGroup(
      title: l10n.status,
      footer: install.releaseCheckMessage.isNotEmpty
          ? install.releaseCheckMessage
          : null,
      children: [
        _fileRow(
          context,
          l10n.jre_executable,
          install.jrePath,
          install.jreExists,
        ),
        _fileRow(
          context,
          l10n.extension_server_jar,
          install.serverPath,
          install.serverExists,
        ),
        ShioriSettingRow(
          title: l10n.installed_version,
          value: installed.isEmpty ? l10n.unknown : installed,
        ),
        ShioriSettingRow(
          title: l10n.latest_version,
          value: latest.isEmpty ? l10n.unknown : latest,
        ),
      ],
    );
  }

  Widget _fileRow(
    BuildContext context,
    String label,
    String value,
    bool exists,
  ) {
    final c = context.shiori.color;
    return ShioriSettingRow(
      title: label,
      value: value.isEmpty ? context.l10n.not_configured : value,
      trailing: Icon(
        exists ? Symbols.check_circle_rounded : Symbols.error_rounded,
        fill: 1,
        color: exists ? c.completed.foreground : c.offline.foreground,
      ),
    );
  }
}
