import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_secrets.dart';
import 'package:mangayomi/modules/more/widgets/dialog_actions.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:shiori/shiori.dart';

/// Where [device] has other values: true takes the file's, false keeps this
/// device's and adds what is missing, null cancels.
Future<bool?> confirmSecrets(
  BuildContext context,
  TachiBkImportPreview preview,
  BackupSecrets secrets,
  BackupSecrets device,
) async {
  final l10n = context.l10n;
  final differing = secrets.differingFrom(device, l10n);
  final holds = _withContents(
    l10n,
    [l10n.backup_holds, ...secrets.describe(l10n)].join('\n'),
    preview,
  );
  if (differing.isEmpty) {
    final proceed = await showShioriConfirm(
      context,
      title: l10n.backup_keys_and_sign_ins,
      message: holds,
      confirmLabel: l10n.restore,
    );
    return proceed ? true : null;
  }
  // A dialog, not a choice sheet: its text scrolls at large sizes.
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => ShioriDialog(
      title: l10n.backup_keys_and_sign_ins,
      content: Text('$holds\n\n${l10n.backup_differs(differing.join(', '))}'),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(dialogContext),
        ),
        ShioriButton.secondary(
          label: l10n.backup_use_file,
          onPressed: () => Navigator.pop(dialogContext, true),
        ),
        ShioriButton(
          label: l10n.backup_keep_device,
          onPressed: () => Navigator.pop(dialogContext, false),
        ),
      ],
    ),
  );
}

/// Names the keys and sign-ins a restore brought.
String cameAlong(AppLocalizations l10n, BackupSecrets brought) {
  final lines = brought.describe(l10n);
  return lines.isEmpty
      ? l10n.backup_nothing_came
      : [l10n.backup_came_along, ...lines].join('\n');
}

Future<bool?> confirmKotatsuRestore(BuildContext context) {
  final l10n = context.l10n;
  return showShioriConfirm(
    context,
    title: l10n.restore_backup,
    message: l10n.restore_kotatsu_warning,
    confirmLabel: l10n.restore_backup,
  );
}

/// An empty library offers Replace first: only that brings settings and
/// extensions back. [kinds] are those a replace takes, null for all.
Future<bool?> chooseImportMode(BuildContext context, {Set<ItemType>? kinds}) {
  final l10n = context.l10n;
  final options = [
    ShioriChoice(
      true,
      l10n.import_mode_keep_existing,
      subtitle: l10n.import_mode_keep_existing_subtitle,
      icon: Symbols.merge_type_rounded,
    ),
    ShioriChoice(
      false,
      l10n.import_mode_replace,
      subtitle: kinds == null
          ? l10n.import_mode_replace_subtitle
          : l10n.import_mode_replace_subtitle_kinds(kindsChoice(kinds)),
      icon: Symbols.delete_sweep_rounded,
    ),
  ];
  return showShioriChoice<bool>(
    context,
    title: l10n.import_mode_title,
    message: kinds == null
        ? l10n.import_mode_message
        : l10n.import_mode_message_kinds(kindsChoice(kinds)),
    options: mangaRepository.countFavorites() == 0
        ? options.reversed.toList()
        : options,
  );
}

/// How the texts on replacing some kinds alone name [kinds].
String kindsChoice(Set<ItemType> kinds) =>
    kinds.length == 1 ? kinds.single.name : 'other';

/// The categories both sides have: the ticked ones are kept.
Future<Map<String, bool>?> resolveCategoryConflicts(
  BuildContext context,
  List<String> conflicts,
) async {
  final l10n = context.l10n;
  final kept = await showShioriMultiChoice<String>(
    context,
    title: l10n.category_conflict_title,
    message: l10n.category_conflict_message,
    selected: conflicts.toSet(),
    confirmLabel: l10n.restore,
    options: [for (final name in conflicts) ShioriChoice(name, name)],
  );
  if (kept == null) return null;
  return {for (final name in conflicts) name: kept.contains(name)};
}

/// For each source the backup names and this device lacks, an installed
/// one to use instead, or none.
Future<Map<String, int>?> resolveSourceConflicts(
  BuildContext context,
  Map<String, ItemType> unmatched,
) async {
  final l10n = context.l10n;
  // The choice sheet answers null when dismissed; "keep" needs its own
  // value.
  const keep = -1;
  final selections = <String, int>{
    for (final name in unmatched.keys) name: keep,
  };
  return showDialog<Map<String, int>>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setState) {
          return ShioriDialog(
            title: l10n.source_conflict_title,
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.source_conflict_message),
                  const SizedBox(height: ShioriSpace.s8),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final MapEntry(key: name, value: itemType)
                            in unmatched.entries)
                          ShioriValueRow<int>(
                            title: name,
                            value: selections[name]!,
                            options: [
                              ShioriChoice(keep, l10n.source_conflict_keep),
                              for (final source in installedSourcesFor(
                                itemType,
                              ))
                                ShioriChoice(
                                  source.id!,
                                  "${source.name} (${source.lang})",
                                ),
                            ],
                            onChanged: (v) =>
                                setState(() => selections[name] = v),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: dialogCancelConfirmActions(
              dialogContext: dialogContext,
              confirmLabel: l10n.restore,
              onCancel: () => Navigator.pop(dialogContext, null),
              onConfirm: () => Navigator.pop(dialogContext, {
                for (final e in selections.entries)
                  if (e.value != keep) e.key: e.value,
              }),
            ),
          );
        },
      );
    },
  );
}

Future<bool?> confirmImportSummary(
  BuildContext context,
  TachiBkImportPreview preview,
) {
  final l10n = context.l10n;
  return showShioriConfirm(
    context,
    title: l10n.import_summary_title,
    message: _withContents(
      l10n,
      l10n.import_summary_message(
        preview.newSeriesCount,
        preview.updatedSeriesCount,
        preview.newChapterCount,
      ),
      preview,
    ),
    confirmLabel: l10n.import_summary_confirm,
  );
}

/// [message] with what the backup holds by kind and of local books.
String _withContents(
  AppLocalizations l10n,
  String message,
  TachiBkImportPreview preview,
) {
  final kinds = preview.titlesByType;
  return [
    message,
    if (kinds.values.any((n) => n > 0))
      l10n.restore_preview_kinds(
        kinds[ItemType.manga] ?? 0,
        kinds[ItemType.anime] ?? 0,
        kinds[ItemType.novel] ?? 0,
      ),
    if (preview.localBooks > 0)
      preview.missingLocalFolders.isEmpty
          ? l10n.restore_preview_local_books(preview.localBooks)
          : l10n.restore_preview_local_folders(
              preview.localBooks,
              preview.missingLocalFolders.join(', '),
            ),
  ].join('\n\n');
}

Future<bool?> confirmReplaceSummary(
  BuildContext context,
  TachiBkImportPreview preview, {
  Set<ItemType>? kinds,
}) async {
  final current = {
    for (final type in ItemType.values)
      type: kinds == null
          ? await mangaRepository.countFavoritesByItemType(type)
          : kinds.contains(type)
          ? (await mangaRepository.getFavoritesNonLocalArchiveByItemType(type))
                .length
          : 0,
  };
  if (!context.mounted) return null;
  final l10n = context.l10n;
  final currentCount = current.values.sum;
  final backupCount = preview.newSeriesCount + preview.updatedSeriesCount;
  return showShioriConfirm(
    context,
    title: kinds == null
        ? l10n.replace_summary_title
        : l10n.replace_summary_title_kinds(kindsChoice(kinds)),
    message: _withContents(
      l10n,
      [
        kinds == null
            ? l10n.replace_summary_message(currentCount, backupCount)
            : l10n.replace_summary_message_kinds(
                kindsChoice(kinds),
                currentCount,
                backupCount,
              ),
        // Next to the backup's own: a backup of manga alone takes the novels
        // and anime away too.
        if (kinds == null && currentCount > 0)
          l10n.replace_summary_current_kinds(
            current[ItemType.manga]!,
            current[ItemType.anime]!,
            current[ItemType.novel]!,
          ),
      ].join('\n\n'),
      preview,
    ),
    confirmLabel: l10n.replace_summary_confirm,
    destructive: true,
  );
}
