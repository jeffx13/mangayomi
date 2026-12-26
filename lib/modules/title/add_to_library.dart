import 'dart:async';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/mark_read_offer.dart';
import 'package:mangayomi/modules/more/widgets/dialog_actions.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_service.dart';
import 'package:mangayomi/services/default_category.dart';
import 'package:mangayomi/modules/library/widgets/category_selection_dialog.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/tracker_links.dart';
import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/manga_identity.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/toast.dart';

enum _DuplicateLibraryAction { addAnyway, migrate }

/// Only warns. [onMigrated] runs when the existing entry took this source.
Future<void> addToLibraryFlow(
  BuildContext context,
  WidgetRef ref,
  Manga model, {
  VoidCallback? onMigrated,
}) async {
  // Read before anything closes the page or the card this was called from.
  final trackers = ref.read(trackerLinksProvider);
  final container = ProviderScope.containerOf(context, listen: false);
  final show = showIdentity(model.name);
  // Those of the very same name first: only they are sure to be this title.
  final duplicates = mangaRepository
      .getFavoritesByItemType(model.itemType)
      .where((m) => m.id != model.id && showIdentity(m.name) == show)
      .sortedBy<num>((m) => m.name == model.name ? 0 : 1);

  if (duplicates.isNotEmpty) {
    final oldManga = duplicates.first;
    final oldSource = oldManga.sourceId != null
        ? sourceRepository.getById(oldManga.sourceId!)
        : null;
    if (!context.mounted) return;
    final canMigrate = canMigrateToSource(oldManga, model);
    final action = await _showAlreadyInLibraryDialog(
      context,
      model,
      duplicateOrigin(oldManga, oldSource?.name),
      // Named as the library has it, which the reader can judge.
      heldName: oldManga.name ?? '',
      sameName: oldManga.name == model.name,
      canMigrate: canMigrate,
      losesDownloads: canMigrate && hasDownloadsToLose(oldManga),
    );
    if (action == null) return;
    if (!context.mounted) return;
    if (action == _DuplicateLibraryAction.migrate) {
      try {
        if (!await _migrateExistingToThisSource(
          context,
          ref,
          oldManga,
          model,
        )) {
          return;
        }
        unawaited(
          trackers
              .linkFound(
                oldManga,
                foundAs: model.id,
                offer: (link) => markReadOffer(container, oldManga, link),
              )
              .then((_) => linkBySourceIds([oldManga])),
        );
        if (context.mounted) onMigrated?.call();
      } catch (e, stack) {
        toastError(e, stack: stack, source: 'migrate from add to library');
      }
      return;
    }
    // addAnyway falls through to the normal add below.
  }
  if (!context.mounted) return;
  final shown = await _addToLibrary(context, ref, model);
  // Asked of [model], as the category dialog closes before its write is in.
  if (model.id case final id? when model.favorite ?? false) {
    // Added from a cover or a tracker's list: nothing of it is loaded yet.
    final loaded = loadAddedTitle(container, id);
    unawaited(
      trackers
          .linkFound(
            model,
            loaded: loaded,
            added: shown?.message,
            change: shown?.change,
            offer: (link) => markReadOffer(container, model, link),
          )
          // After it, so that what was picked comes first.
          .then((_) => linkBySourceIds([model])),
    );
  }
}

/// Returns the message it showed, with its button, where it showed one.
Future<({String message, ShioriToastAction change})?> _addToLibrary(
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
    if (!navigator.mounted) return null;
    final l10n = navigator.context.l10n;
    final message = added.isEmpty
        ? l10n.added_to_library
        : l10n.added_to_category(added.map((c) => c.name).join(', '));
    final change = ShioriToastAction(l10n.change, () {
      if (navigator.mounted) ask();
    });
    botToast(message, tone: ShioriToastTone.success, actions: [change]);
    return (message: message, change: change);
  }
  if (categoryRepository.isNotEmptyByItemType(model.itemType)) {
    if (navigator.mounted) await ask();
  } else {
    model.favorite = true;
    model.dateAdded = DateTime.now().millisecondsSinceEpoch;
    await mangaRepository.save(model);
  }
  return null;
}

Future<_DuplicateLibraryAction?> _showAlreadyInLibraryDialog(
  BuildContext context,
  Manga model,
  String oldSourceName, {
  required String heldName,
  required bool sameName,
  required bool canMigrate,
  required bool losesDownloads,
}) {
  final l10n = l10nLocalizations(context)!;
  return showDialog<_DuplicateLibraryAction>(
    context: context,
    builder: (ctx) => ShioriDialog(
      title: model.name ?? '',
      content: Text(
        [
          l10n.already_in_library(oldSourceName, heldName),
          if (losesDownloads) l10n.migrate_deletes_downloads(1),
        ].join('\n\n'),
      ),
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
            // Migrating can delete downloads, and a spelling may differ.
            variant: sameName
                ? ShioriButtonVariant.primary
                : ShioriButtonVariant.secondary,
            label: l10n.migrate,
            onPressed: () =>
                Navigator.pop(ctx, _DuplicateLibraryAction.migrate),
          ),
      ],
    ),
  );
}

/// False when it could not, which it says, or was called off.
Future<bool> _migrateExistingToThisSource(
  BuildContext context,
  WidgetRef ref,
  Manga oldManga,
  Manga newManga,
) async {
  final l10n = context.l10n;
  final destinationSource = newManga.sourceId == null
      ? null
      : sourceRepository.getById(newManga.sourceId!);
  if (destinationSource == null || newManga.link == null) {
    botToast(l10n.source_not_installed_named(newManga.source ?? ''));
    return false;
  }
  final navigator = Navigator.of(context, rootNavigator: true);
  Future<T> showingBusy<T>(Future<T> Function() work) async {
    final hideBusy = showBusyDialog(
      navigator.context,
      l10n.mass_migration_migrating_selected(newManga.source ?? ''),
    );
    try {
      return await work();
    } finally {
      hideBusy();
    }
  }

  final selectedManga = MManga(
    name: newManga.name,
    link: newManga.link,
    imageUrl: newManga.imageUrl,
  );
  final preview = await showingBusy(
    () => ref.read(
      getDetailProvider(url: newManga.link!, source: destinationSource).future,
    ),
  );
  if (preview.chapters?.isEmpty ?? true) {
    botToast(
      oldManga.itemType == ItemType.anime
          ? l10n.mass_migration_no_destination_episodes
          : l10n.mass_migration_no_destination_chapters,
    );
    return false;
  }
  final lost = marksLeftBehind(oldManga, destinationSource, preview);
  if (lost > 0 &&
      (!navigator.mounted ||
          !await showShioriConfirm(
            navigator.context,
            title: newManga.name ?? '',
            message: l10n.migrate_loses_marks(
              countOfChapters(l10n, oldManga.itemType, lost),
            ),
            confirmLabel: l10n.migrate,
            cancelLabel: l10n.cancel,
            destructive: true,
          ))) {
    return false;
  }
  await showingBusy(
    () => migrateLibraryItem(
      ref: ref,
      oldManga: oldManga,
      selectedManga: selectedManga,
      preview: preview,
      destinationSource: destinationSource,
    ),
  );
  return true;
}
