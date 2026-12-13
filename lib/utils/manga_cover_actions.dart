import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/repositories/manga_repository.dart';

const _maxCoverBytes = 5000000;

extension Uint8ListExtensions on Uint8List {
  /// This image as a cover, or null (silently) when it is 5 MB or more.
  Uint8List? get coverIfSmall => lengthInBytes < _maxCoverBytes ? this : null;

  Uint8List? get getCoverImage {
    final cover = coverIfSmall;
    if (cover == null) {
      final size = lengthInBytes / 1000000;
      botToast(
        localizedMessage(
          (l10n) => l10n.cover_too_large(size.toStringAsFixed(1)),
        ),
      );
    }
    return cover;
  }
}

/// Shows the "use this as cover" confirmation.
/// Returns whether the user confirmed.
Future<bool> confirmUseAsMangaCover(BuildContext context) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (context) => ShioriDialog(
      title: context.l10n.use_this_as_cover_art,
      actions: [
        ShioriButton.quiet(
          label: context.l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        ShioriButton(
          label: context.l10n.ok,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
  return res ?? false;
}

/// Applies [bytes] as [manga]'s custom cover and saves it
Future<void> applyMangaCover(
  BuildContext context,
  Manga manga,
  Uint8List? bytes,
) async {
  final coverImage = bytes?.getCoverImage;
  if (coverImage == null) return;
  await mangaRepository.save(
    manga
      ..customCoverImage = coverImage
      ..coverStamp = null,
  );
  if (context.mounted) botToast(context.l10n.cover_updated, second: 3);
}
