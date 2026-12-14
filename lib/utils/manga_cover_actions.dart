import 'dart:math' show min;
import 'dart:typed_data';
import 'dart:ui' as ui;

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

  /// This image as a cover: as it is under 5 MB, else scaled down to fit
  /// within 1000 x 1500, its shape kept; null when it can't be decoded.
  Future<Uint8List?> fitCover() async {
    if (lengthInBytes < _maxCoverBytes) return this;
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(this);
      final image = await ui.ImageDescriptor.encoded(buffer);
      final scale = min(1.0, min(1000 / image.width, 1500 / image.height));
      final codec = await image.instantiateCodec(
        targetWidth: (image.width * scale).ceil(),
        targetHeight: (image.height * scale).ceil(),
      );
      final frame = await codec.getNextFrame();
      final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      frame.image.dispose();
      codec.dispose();
      image.dispose();
      buffer.dispose();
      return png?.buffer.asUint8List().coverIfSmall;
    } catch (_) {
      return null;
    }
  }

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
