import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/more/settings/downloads/providers/downloads_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/utils/local_directory_access.dart';
import 'package:shiori/shiori.dart';

/// Where downloads go: the app's own folder, or one picked on the device
/// (on iOS a folder in Files the app keeps access to). Downloads made so
/// far stay where they are, and that is said before it changes. The one
/// picker for Downloads and Data and storage.
Future<void> pickDownloadLocation(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final location = ref.read(downloadLocationStateProvider);
  final pickCustom = await showShioriChoice<bool>(
    context,
    title: l10n.download_location,
    selected: location.$2.isNotEmpty,
    options: [
      ShioriChoice(false, l10n.default0, subtitle: location.$1),
      ShioriChoice(
        true,
        l10n.custom_location,
        subtitle: location.$2.isEmpty ? null : location.$2,
      ),
    ],
  );
  if (pickCustom == null || !context.mounted) return;
  final String? chosen = !pickCustom
      ? ''
      : Platform.isIOS
      ? await LocalDirectoryAccess.pickDirectory(context)
      : await FilePicker.getDirectoryPath(
          linuxOptions: const LinuxOptions(lockParentWindow: true),
        );
  if (chosen == null || chosen == location.$2 || !context.mounted) return;
  if ((await downloadRepository.getAllIds()).isNotEmpty) {
    if (!context.mounted) return;
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.download_location,
      message: l10n.downloads_stay_where_they_are,
      confirmLabel: l10n.ok,
      cancelLabel: l10n.cancel,
    );
    if (!confirmed) return;
  }
  ref.read(downloadLocationStateProvider.notifier).set(chosen);
}
