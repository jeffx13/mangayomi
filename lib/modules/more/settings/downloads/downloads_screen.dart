import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/download_manager/video_choice.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/local_books/local_titles.dart'
    show folderLabel;
import 'package:mangayomi/services/local_books/folder_rules.dart';
import 'package:mangayomi/services/local_books/local_folder_edits.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';
import 'package:mangayomi/modules/more/settings/downloads/pick_local_folder.dart';
import 'package:mangayomi/modules/manga/download/providers/download_provider.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/modules/more/settings/downloads/widgets/auto_download_group.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/modules/more/settings/downloads/download_location_picker.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';

class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen> {
  /// Whether a rescan of the local folders started here is in progress.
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
    final saveAsCBZArchiveState = ref.watch(saveAsCBZArchiveStateProvider);
    final deleteDownloadAfterReading = ref.watch(
      deleteDownloadAfterReadingStateProvider,
    );
    final onlyOnWifiState = ref.watch(onlyOnWifiStateProvider);
    final concurrentDownloads = ref.watch(concurrentDownloadsStateProvider);
    final allowConcurrentDownloads = ref.watch(
      allowConcurrentDownloadsStateProvider,
    );
    final downloadDelaySeconds = ref.watch(downloadDelaySecondsStateProvider);
    final localFolders = ref.watch(localFoldersStateProvider);
    final report = ref.watch(localScanReportStateProvider);
    final downloadLocation = ref.watch(downloadLocationStateProvider);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.downloads)),
      body: ListView(
        padding: pageInsets(context),
        children: [
          // Where downloads go and how they are kept; the screen's title
          // already names them.
          ShioriSettingsGroup(
            children: [
              ShioriSettingRow(
                autofocus: isTv,
                icon: Symbols.folder_open_rounded,
                title: l10n.download_location,
                subtitle: downloadLocation.$2.isEmpty
                    ? downloadLocation.$1
                    : downloadLocation.$2,
                onTap: () => pickDownloadLocation(context, ref),
              ),
              ShioriSwitchRow(
                title: l10n.only_on_wifi,
                value: onlyOnWifiState,
                onChanged: (v) {
                  ref.read(onlyOnWifiStateProvider.notifier).set(v);
                  if (!v) releaseWifiWait(ref);
                },
              ),
              ShioriSwitchRow(
                title: l10n.keep_screen_on_while_downloading,
                subtitle: isIOS
                    ? l10n.keep_screen_on_while_downloading_subtitle
                    : null,
                value: ref.watch(keepScreenOnWhileDownloadingStateProvider),
                onChanged: (v) => ref
                    .read(keepScreenOnWhileDownloadingStateProvider.notifier)
                    .set(v),
              ),
              ShioriValueRow<int>(
                title: l10n.download_video_quality,
                description: l10n.download_video_quality_subtitle,
                value: ref.watch(downloadVideoQualityStateProvider),
                options: [
                  ShioriChoice(
                    VideoDownloadChoice.first.index,
                    l10n.download_video_first,
                  ),
                  ShioriChoice(
                    VideoDownloadChoice.best.index,
                    l10n.download_video_best,
                  ),
                  ShioriChoice(
                    VideoDownloadChoice.smallest.index,
                    l10n.download_video_smallest,
                  ),
                ],
                onChanged: (v) =>
                    ref.read(downloadVideoQualityStateProvider.notifier).set(v),
              ),
              ShioriSwitchRow(
                title: l10n.save_as_cbz_archive,
                value: saveAsCBZArchiveState,
                onChanged: (v) =>
                    ref.read(saveAsCBZArchiveStateProvider.notifier).set(v),
              ),
              ShioriSwitchRow(
                title: l10n.include_danmaku,
                value: ref.watch(
                  danmakuOptionsStateProvider.select((o) => o.download),
                ),
                onChanged: (v) => ref
                    .read(danmakuOptionsStateProvider.notifier)
                    .set((o) => o.download = v),
              ),
              ShioriSwitchRow(
                title: l10n.delete_download_after_reading,
                value: deleteDownloadAfterReading,
                onChanged: (v) => ref
                    .read(deleteDownloadAfterReadingStateProvider.notifier)
                    .set(v),
              ),
              if (deleteDownloadAfterReading) ...[
                ShioriValueRow<int>(
                  title: l10n.delete_after_reading_slot,
                  description: l10n.delete_after_reading_slot_subtitle,
                  value: ref.watch(deleteAfterReadingSlotStateProvider),
                  options: [
                    ShioriChoice(0, l10n.delete_after_reading_last),
                    for (var n = 1; n <= 4; n++)
                      ShioriChoice(n, l10n.delete_after_reading_nth(n)),
                  ],
                  onChanged: (v) => ref
                      .read(deleteAfterReadingSlotStateProvider.notifier)
                      .set(v),
                ),
                ShioriSwitchRow(
                  title: l10n.delete_bookmarked_after_reading,
                  value: ref.watch(deleteBookmarkedAfterReadingStateProvider),
                  onChanged: (v) => ref
                      .read(deleteBookmarkedAfterReadingStateProvider.notifier)
                      .set(v),
                ),
              ],
            ],
          ),
          const AutoDownloadGroup(),
          ShioriSettingsGroup(
            title: l10n.download_queue,
            children: [
              ShioriSwitchRow(
                title: l10n.allow_concurrent_downloads,
                subtitle: l10n.allow_concurrent_downloads_subtitle,
                value: allowConcurrentDownloads,
                onChanged: (v) => ref
                    .read(allowConcurrentDownloadsStateProvider.notifier)
                    .set(v),
              ),
              if (allowConcurrentDownloads)
                ShioriSliderRow(
                  title: l10n.concurrent_downloads,
                  value: concurrentDownloads.toDouble(),
                  min: 1,
                  // Room for a value set higher before this was a slider.
                  max: concurrentDownloads > 20
                      ? concurrentDownloads.toDouble()
                      : 20,
                  divisions: concurrentDownloads > 20
                      ? concurrentDownloads - 1
                      : 19,
                  onChanged: (v) => ref
                      .read(concurrentDownloadsStateProvider.notifier)
                      .set(v.round(), end: false),
                  onChangeEnd: (v) => ref
                      .read(concurrentDownloadsStateProvider.notifier)
                      .set(v.round()),
                ),
              ShioriSliderRow(
                title: l10n.download_delay,
                subtitle: downloadDelaySeconds == 0
                    ? l10n.download_delay_subtitle
                    : null,
                value: downloadDelaySeconds.toDouble(),
                min: 0,
                max: 120,
                divisions: 120,
                valueLabel: (v) => l10n.seconds_short(v.round()),
                defaultValue: 0,
                onReset: () =>
                    ref.read(downloadDelaySecondsStateProvider.notifier).set(0),
                resetTooltip: l10n.reset,
                onChanged: (v) => ref
                    .read(downloadDelaySecondsStateProvider.notifier)
                    .set(v.round(), end: false),
                onChangeEnd: (v) => ref
                    .read(downloadDelaySecondsStateProvider.notifier)
                    .set(v.round()),
              ),
            ],
          ),
          ShioriSettingsGroup(
            title: l10n.local_folder,
            children: [
              FutureBuilder<LocalFolder?>(
                future: _defaultFolder,
                builder: (context, snapshot) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (snapshot.data?.path != null)
                      _localFolderRow(
                        l10n,
                        snapshot.data!,
                        report,
                        isDefault: true,
                      ),
                    for (final folder in localFolders)
                      _localFolderRow(l10n, folder, report),
                  ],
                ),
              ),
              ShioriValueRow<String>(
                icon: Symbols.menu_book_rounded,
                title: l10n.add_new_books_to,
                description: Platform.isIOS
                    ? l10n.keep_books_downloaded_tip
                    : null,
                value: ref.watch(booksFolderNameStateProvider),
                options: [
                  ShioriChoice('local', l10n.on_this_device),
                  for (final folder in localFolders)
                    if (folder.name != null)
                      ShioriChoice(folder.name!, folder.name!),
                ],
                onChanged: (v) =>
                    ref.read(booksFolderNameStateProvider.notifier).set(v),
              ),
              ShioriSettingRow(
                icon: Symbols.create_new_folder_rounded,
                title: l10n.add_local_folder,
                subtitle: Platform.isIOS ? l10n.pick_folder_hint : null,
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
                onTap: () => _showHelpDialog(context),
              ),
            ],
          ),
        ],
      ),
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
          '$name\n${shortLocation(folder.path ?? '', home: _home)}\n\n${l10n.remove_local_folder_confirm(titles)}',
      confirmLabel: l10n.remove,
    );
    if (!confirmed) return;
    ref.read(localFoldersStateProvider.notifier).remove(name);
  }

  static final _home =
      Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];

  /// One folder the library is read from: the app's own, then the ones
  /// added here, with where it is and how its last scan went.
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
    final location = shortLocation(folderPath, home: _home);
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

  void _showHelpDialog(BuildContext context) {
    final data = (
      "LocalFolder",
      [
        (
          "MangaName",
          [
            ("cover.jpg", Symbols.image_rounded),
            (
              "Chapter1",
              [
                ("Page1.jpg", Symbols.image_rounded),
                ("Page2.jpeg", Symbols.image_rounded),
                ("Page3.png", Symbols.image_rounded),
                ("Page4.webp", Symbols.image_rounded),
              ],
            ),
            ("Chapter2.cbz", Symbols.folder_zip_rounded),
            ("Chapter3.zip", Symbols.folder_zip_rounded),
            ("Chapter4.cbt", Symbols.folder_zip_rounded),
            ("Chapter5.tar", Symbols.folder_zip_rounded),
          ],
        ),
        (
          "AnimeName",
          [
            ("cover.jpg", Symbols.image_rounded),
            ("Episode1.mp4", Symbols.video_file_rounded),
            (
              "Episode1_subtitles",
              [
                ("en.srt", Symbols.subtitles_rounded),
                ("de.srt", Symbols.subtitles_rounded),
              ],
            ),
            ("Episode2.mov", Symbols.video_file_rounded),
            ("Episode3.avi", Symbols.video_file_rounded),
            ("Episode4.flv", Symbols.video_file_rounded),
            ("Episode5.wmv", Symbols.video_file_rounded),
            ("Episode6.mpeg", Symbols.video_file_rounded),
            ("Episode7.mkv", Symbols.video_file_rounded),
          ],
        ),
        (
          "NovelName",
          [
            ("cover.jpg", Symbols.image_rounded),
            ("NovelName.epub", Symbols.book_rounded),
          ],
        ),
      ],
    );

    Widget buildSubFolder((String, dynamic) data, int level) {
      if (data.$2 is List) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  for (int i = 1; i < level; i++)
                    const WidgetSpan(child: SizedBox(width: ShioriSpace.s24)),
                  if (level > 0)
                    WidgetSpan(
                      child: Icon(
                        Symbols.subdirectory_arrow_right_rounded,
                        fill: 1,
                      ),
                    ),
                  WidgetSpan(child: Icon(Symbols.folder_rounded, fill: 1)),
                  const WidgetSpan(child: SizedBox(width: ShioriSpace.s4)),
                  TextSpan(text: data.$1),
                ],
              ),
            ),
            ...(data.$2 as List<(String, dynamic)>).map(
              (e) => buildSubFolder(e, level + 1),
            ),
          ],
        );
      }
      return Text.rich(
        TextSpan(
          children: [
            for (int i = 1; i < level; i++)
              const WidgetSpan(child: SizedBox(width: ShioriSpace.s24)),
            if (level > 0)
              WidgetSpan(
                child: Icon(Symbols.subdirectory_arrow_right_rounded, fill: 1),
              ),
            WidgetSpan(child: Icon(data.$2 as IconData)),
            const WidgetSpan(child: SizedBox(width: ShioriSpace.s4)),
            TextSpan(text: data.$1),
          ],
        ),
      );
    }

    showDialog(
      context: context,
      builder: (context) => ShioriDialog(
        title: context.l10n.local_folder_structure,
        // As tall as the tree, up to six tenths of the screen.
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.width(0.6),
            maxHeight: context.height(0.6),
          ),
          child: SingleChildScrollView(child: buildSubFolder(data, 0)),
        ),
        actions: [
          ShioriButton.quiet(
            label: MaterialLocalizations.of(context).closeButtonLabel,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
