import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/local_books/local_titles.dart'
    show folderLabel;
import 'package:mangayomi/services/local_books/folder_rules.dart';
import 'package:mangayomi/services/local_books/local_folder_edits.dart';
import 'package:mangayomi/services/local_books/local_folder_providers.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';
import 'package:mangayomi/modules/settings/downloads/folder_place.dart';
import 'package:mangayomi/modules/settings/downloads/local_folder_help.dart';
import 'package:mangayomi/modules/settings/downloads/pick_local_folder.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/toast.dart';

class LocalFolderSettings extends ConsumerStatefulWidget {
  const LocalFolderSettings({super.key});

  @override
  ConsumerState<LocalFolderSettings> createState() =>
      _LocalFolderSettingsState();
}

class _LocalFolderSettingsState extends ConsumerState<LocalFolderSettings> {
  bool _scanning = false;

  late final Future<LocalFolder?> _defaultFolder = getDefaultLocalFolder();

  /// Rescans the local folders and says how it went: [restored] names a
  /// folder whose access was just given back.
  Future<void> _rescan({String? restored}) async {
    if (_scanning) return;
    final l10n = context.l10n;
    setState(() => _scanning = true);
    try {
      // After any scan already running, which may have missed a new folder.
      await ref.read(localScanProvider)(asked: true);
      final folders = ref.read(localScanReportStateProvider).folders;
      final back =
          restored != null &&
          folders.any(
            (f) => f.name == restored && f.reach == FolderReach.reachable,
          );
      final found = folders.fold<int>(0, (sum, f) => sum + f.titles);
      botToast(
        back
            ? l10n.local_folder_access_restored(restored)
            : found == 0
            ? l10n.onboarding_local_empty
            : l10n.local_folders_read,
        second: back ? 3 : 2,
      );
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localFolders = ref.watch(localFoldersStateProvider);
    final report = ref.watch(localScanReportStateProvider);
    final l10n = context.l10n;
    return ShioriSettingsGroup(
      children: [
        FutureBuilder<LocalFolder?>(
          future: _defaultFolder,
          builder: (context, snapshot) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (snapshot.data?.path != null)
                _localFolderRow(l10n, snapshot.data!, report, isDefault: true),
              for (final folder in localFolders)
                _localFolderRow(l10n, folder, report),
            ],
          ),
        ),
        ShioriValueRow<String>(
          icon: Symbols.menu_book_rounded,
          title: l10n.add_new_books_to,
          description: isIOS ? l10n.keep_books_downloaded_tip : null,
          value: ref.watch(booksFolderNameStateProvider),
          options: [
            ShioriChoice('local', l10n.on_this_device),
            for (final folder in localFolders)
              if (folder.name != null) ShioriChoice(folder.name!, folder.name!),
          ],
          onChanged: (v) =>
              ref.read(booksFolderNameStateProvider.notifier).set(v),
        ),
        ShioriSettingRow(
          icon: Symbols.create_new_folder_rounded,
          title: l10n.add_local_folder,
          subtitle: isIOS ? l10n.pick_folder_hint : null,
          onTap: _addLocalFolder,
        ),
        ShioriSettingRow(
          icon: Symbols.refresh_rounded,
          title: l10n.rescan_local_folder,
          enabled: !_scanning,
          trailing: _scanning ? const ShioriLoading.inline() : null,
          onTap: _rescan,
        ),
        ShioriSettingRow(
          icon: Symbols.help_rounded,
          title: l10n.local_folder_structure,
          onTap: () => showLocalFolderHelp(context),
        ),
      ],
    );
  }

  Future<void> _addLocalFolder() async {
    final picked = await pickLocalFolder(context, ref);
    if (picked == null || !mounted) return;
    // Its books show up now, not at the next launch.
    await _rescan(restored: picked.added ? null : picked.folder.name);
  }

  /// Picks the folder again for [folder], which keeps its name and titles.
  Future<void> _changeLocation(LocalFolder folder) async {
    final path = await pickFolderPath(context);
    if (path == null || !mounted) return;
    final name = folder.name ?? '';
    final others = [
      for (final f in await getAllLocalFolders())
        if (f.name != name) f,
    ];
    final clash = overlappingFolder(
      path,
      others,
      ignoreCase: foldersIgnoreCase,
    );
    if (clash != null) {
      if (mounted) {
        botToast(
          context.l10n.local_folder_overlap(clash.folder.name ?? ''),
          second: 4,
        );
      }
      return;
    }
    ref.read(localFoldersStateProvider.notifier).changeLocation(name, path);
    await _rescan(restored: name);
  }

  Future<void> _renameFolder(LocalFolder folder) async {
    final l10n = context.l10n;
    final name = folder.name ?? '';
    final others = [
      for (final f in await getAllLocalFolders())
        if (f.name != name) f.name ?? '',
    ];
    if (!mounted) return;
    final newName = await showShioriPrompt(
      context,
      title: l10n.rename,
      label: l10n.name,
      confirmLabel: l10n.rename,
      initialValue: name,
      validator: (text) => switch (checkFolderName(text, others)) {
        NameProblem.invalid => l10n.local_folder_name_invalid,
        NameProblem.used => l10n.local_folder_name_used(text.trim()),
        NameProblem.empty || null => null,
      },
    );
    if (newName == null || newName.trim().isEmpty) return;
    await ref
        .read(localFoldersStateProvider.notifier)
        .rename(name, newName.trim());
    if (mounted) await _rescan();
  }

  Future<void> _removeFolder(LocalFolder folder) async {
    final l10n = context.l10n;
    final name = folder.name ?? '';
    final titles = await countFolderTitles(name);
    if (!mounted) return;
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.remove_local_folder,
      message:
          '$name\n${folderPlace(context, folder.path ?? '')}\n\n${l10n.remove_local_folder_confirm(titles)}',
      confirmLabel: l10n.remove,
    );
    if (!confirmed) return;
    ref.read(localFoldersStateProvider.notifier).remove(name);
  }

  Widget _localFolderRow(
    AppLocalizations l10n,
    LocalFolder folder,
    LocalScanReport report, {
    bool isDefault = false,
  }) {
    final folderName = folder.name ?? "";
    final folderPath = folder.path ?? "";
    final scanned = report.folders
        .where((f) => f.name == folderName)
        .firstOrNull;
    final lost = scanned != null && scanned.reach != FolderReach.reachable;
    final status = scanned == null
        ? null
        : switch (scanned.reach) {
            FolderReach.reachable => l10n.local_folder_titles(scanned.titles),
            FolderReach.accessLost => l10n.local_folder_access_lost,
            FolderReach.cantReach => l10n.local_folder_cant_reach,
          };
    final location = folderPlace(
      context,
      folderPath,
      ours: isDefault ? p.dirname(folderPath) : null,
    );
    return ShioriSettingRow(
      key: Key('folder_${folderName}_${folderPath.hashCode}'),
      icon: isDefault ? Symbols.home_rounded : Symbols.folder_rounded,
      title: isDefault
          ? '${folderLabel(l10n, folderName)} · ${l10n.default0}'
          : folderName,
      subtitle: status == null ? location : '$location\n$status',
      trailing: isDefault
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (lost)
                  ShioriButton.quiet(
                    label: l10n.local_folder_repick,
                    onPressed: () => _changeLocation(folder),
                  ),
                ShioriMenuButton(
                  tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
                  items: [
                    ShioriMenuItem(
                      label: l10n.rename,
                      icon: Symbols.edit_rounded,
                      onSelected: () => _renameFolder(folder),
                    ),
                    ShioriMenuItem(
                      label: l10n.local_folder_change_location,
                      icon: Symbols.drive_file_move_rounded,
                      onSelected: () => _changeLocation(folder),
                    ),
                    ShioriMenuItem(
                      label: l10n.remove_local_folder,
                      icon: Symbols.link_off_rounded,
                      onSelected: () => _removeFolder(folder),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
