import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/mass_migration/services/mass_migration_service.dart';
import 'package:mangayomi/modules/library/utils/default_category.dart';
import 'package:mangayomi/modules/library/widgets/category_selection_dialog.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/manga_identity.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;

enum _DuplicateLibraryAction { addAnyway, migrate }

/// "Add to library", from a title's page or a long press on its cover: checks
/// whether this exact title is already favorited under a different source
/// first, so the same manga can't end up as two separate library entries by
/// accident. Only warns: the underlying add still runs unchanged when there's
/// no duplicate, or once the user picks Add Anyway.
///
/// [onMigrated] runs once the existing entry follows this source instead, and
/// [model]'s own row is gone.
Future<void> addToLibraryFlow(
  BuildContext context,
  WidgetRef ref,
  Manga model, {
  VoidCallback? onMigrated,
}) async {
  final duplicates = (await mangaRepository.findFavoritesByItemTypeAndName(
    model.itemType,
    model.name,
  )).where((m) => m.id != model.id).toList();

  if (duplicates.isNotEmpty) {
    final oldManga = duplicates.first;
    final oldSource = oldManga.sourceId != null
        ? sourceRepository.getById(oldManga.sourceId!)
        : null;
    if (!context.mounted) return;
    final action = await _showAlreadyInLibraryDialog(
      context,
      model,
      duplicateOrigin(oldManga, oldSource?.name),
      canMigrate: canMigrateToSource(oldManga, model),
    );
    if (action == null) return;
    if (!context.mounted) return;
    if (action == _DuplicateLibraryAction.migrate) {
      try {
        final failure = await _migrateExistingToThisSource(
          ref,
          oldManga,
          model,
          context.l10n,
        );
        if (failure != null) {
          botToast(failure);
        } else if (context.mounted) {
          onMigrated?.call();
        }
      } catch (e, stack) {
        toastError(e, stack: stack, source: 'migrate from add to library');
      }
      return;
    }
    // addAnyway falls through to the normal add below.
  }
  if (context.mounted) await _addToLibrary(context, ref, model);
}

Future<void> _addToLibrary(
  BuildContext context,
  WidgetRef ref,
  Manga model,
) async {
  // The message outlives the page, or the card, the title was added from.
  final navigator = Navigator.of(context);
  Future<void> ask() => showCategorySelectionDialog(
    context: navigator.context,
    ref: ref,
    itemType: model.itemType,
    singleManga: model,
  );
  final added = await addToDefaultCategory(model);
  if (added != null) {
    if (!navigator.mounted) return;
    final l10n = navigator.context.l10n;
    botToast(
      added.isEmpty
          ? l10n.added_to_library
          : l10n.added_to_category(added.map((c) => c.name).join(', ')),
      tone: ShioriToastTone.success,
      actions: [
        ShioriToastAction(l10n.change, () {
          if (navigator.mounted) ask();
        }),
      ],
    );
    return;
  }
  if (categoryRepository.isNotEmptyByItemType(model.itemType)) {
    if (navigator.mounted) await ask();
  } else {
    model.favorite = true;
    model.dateAdded = DateTime.now().millisecondsSinceEpoch;
    await mangaRepository.save(model);
  }
}

Future<_DuplicateLibraryAction?> _showAlreadyInLibraryDialog(
  BuildContext context,
  Manga model,
  String oldSourceName, {
  required bool canMigrate,
}) {
  final l10n = l10nLocalizations(context)!;
  return showDialog<_DuplicateLibraryAction>(
    context: context,
    builder: (ctx) => ShioriDialog(
      title: model.name ?? '',
      content: Text(l10n.already_in_library(oldSourceName, model.name ?? '')),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(ctx),
        ),
        ShioriButton.secondary(
          label: l10n.add_anyway,
          onPressed: () =>
              Navigator.pop(ctx, _DuplicateLibraryAction.addAnyway),
        ),
        if (canMigrate)
          ShioriButton(
            label: l10n.migrate,
            onPressed: () =>
                Navigator.pop(ctx, _DuplicateLibraryAction.migrate),
          ),
      ],
    ),
  );
}

/// Rewrites [oldManga] (the existing library entry) to track this source
/// instead, by the same path as the Migrate screen, which folds [newManga]
/// into it. Returns why it could not, null when it did.
Future<String?> _migrateExistingToThisSource(
  WidgetRef ref,
  Manga oldManga,
  Manga newManga,
  AppLocalizations l10n,
) async {
  final destinationSource = newManga.sourceId == null
      ? null
      : sourceRepository.getById(newManga.sourceId!);
  if (destinationSource == null || newManga.link == null) {
    return l10n.source_not_added;
  }

  final selectedManga = MManga(
    name: newManga.name,
    link: newManga.link,
    imageUrl: newManga.imageUrl,
  );
  final preview = await ref.read(
    getDetailProvider(url: newManga.link!, source: destinationSource).future,
  );
  if (preview.chapters?.isEmpty ?? true) {
    return l10n.mass_migration_no_destination_chapters;
  }
  await migrateLibraryItem(
    ref: ref,
    oldManga: oldManga,
    selectedManga: selectedManga,
    preview: preview,
    destinationSource: destinationSource,
  );
  return null;
}
