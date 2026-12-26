import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/settings/downloads/folder_place.dart';
import 'package:mangayomi/modules/settings/downloads/pick_local_folder.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:path/path.dart' as p;
import 'package:shiori/shiori.dart';

/// Where downloads go, of [location]'s own default and the folder picked in
/// its place.
String downloadPlace(BuildContext context, (String, String) location) {
  final (ours, picked) = location;
  return folderPlace(
    context,
    picked.isEmpty ? ours : picked,
    ours: p.dirname(ours),
  );
}

/// Picks where downloads go, for Downloads and for Data and storage; those
/// already made stay where they are.
Future<void> pickDownloadLocation(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final location = ref.read(downloadLocationStateProvider);
  final pickCustom = await showShioriChoice<bool>(
    context,
    title: l10n.download_location,
    selected: location.$2.isNotEmpty,
    options: [
      ShioriChoice(
        false,
        l10n.default0,
        subtitle: downloadPlace(context, (location.$1, '')),
      ),
      ShioriChoice(
        true,
        l10n.custom_location,
        subtitle: location.$2.isEmpty ? null : downloadPlace(context, location),
      ),
    ],
  );
  if (pickCustom == null || !context.mounted) return;
  final String? chosen = pickCustom ? await pickFolderPath(context) : '';
  if (chosen == null || chosen == location.$2 || !context.mounted) return;
  if ((await downloadRepository.getAllIds()).isNotEmpty) {
    if (!context.mounted) return;
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.download_location,
      message: l10n.downloads_stay_where_they_are,
      confirmLabel: l10n.change,
      cancelLabel: l10n.cancel,
    );
    if (!confirmed) return;
  }
  ref.read(downloadLocationStateProvider.notifier).set(chosen);
}
