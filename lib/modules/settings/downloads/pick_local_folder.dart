import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/local_books/local_folder_providers.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/local_books/folder_rules.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// Asks for a folder; null when closed. On iOS only its own picker, as
/// cancelling the other one opened a second.
Future<String?> pickFolderPath(BuildContext context) async => isIOS
    ? await LocalDirectoryAccess.pickDirectory(context)
    : await FilePicker.getDirectoryPath(
        linuxOptions: const LinuxOptions(lockParentWindow: true),
      );

/// What picking a folder to add came to.
typedef PickedFolder = ({LocalFolder folder, bool added});

/// Picks a folder and adds it, refusing one that overlaps another unless that
/// one could not be opened: then it gets its access back, with `added: false`.
Future<PickedFolder?> pickLocalFolder(
  BuildContext context,
  WidgetRef ref,
) async {
  final path = await pickFolderPath(context);
  if (path == null || !context.mounted) return null;
  final folders = await getAllLocalFolders();
  final unreachable = {
    for (final report in ref.read(localScanReportStateProvider).folders)
      if (report.reach != FolderReach.reachable) report.name,
  };
  final plan = planFolderPick(
    path,
    folders,
    unreachable: unreachable,
    ignoreCase: foldersIgnoreCase,
  );
  switch (plan.kind) {
    case FolderPick.overlap:
      if (context.mounted) {
        botToast(
          context.l10n.local_folder_overlap(plan.folder?.name ?? ''),
          second: 4,
        );
      }
      return null;
    case FolderPick.reconnect:
      return (folder: plan.folder!, added: false);
    case FolderPick.add:
      final notifier = ref.read(localFoldersStateProvider.notifier);
      final name = notifier.add(path);
      return (folder: LocalFolder(name: name, path: path), added: true);
  }
}
