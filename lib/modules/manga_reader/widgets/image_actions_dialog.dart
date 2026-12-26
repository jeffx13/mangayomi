import 'dart:io';
import 'dart:typed_data';

import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/utils/manga_cover_actions.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/widgets/image_actions_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
import 'package:mangayomi/services/saved_photos.dart';

/// What a long press on a page offers.
class ImageActionsDialog {
  /// [translating] and [onTranslate] turn the pages' translation on and off,
  /// [onLoadAgain] fetches this one anew; a page without its picture has
  /// these alone.
  static Future<void> show({
    required BuildContext context,
    required UChapDataPreload data,
    required Manga manga,
    required bool translating,
    required VoidCallback onTranslate,
    required VoidCallback onLoadAgain,
  }) async {
    final picture = data.isTransitionPage
        ? null
        : await _pictureOf(context, data, manga, say: false);
    if (data.isTransitionPage || !context.mounted) return;
    showShioriSheet<void>(
      context,
      builder: (context) {
        Widget row(IconData icon, String label, VoidCallback act) => ListTile(
          leading: Icon(icon, color: context.shiori.color.accentInk),
          title: Text(label),
          onTap: () {
            Navigator.pop(context);
            act();
          },
        );
        final rows = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row(
              Symbols.translate_rounded,
              translating
                  ? context.l10n.reader_show_original
                  : context.l10n.reader_translate_page,
              onTranslate,
            ),
            row(
              Symbols.refresh_rounded,
              context.l10n.reader_load_page_again,
              onLoadAgain,
            ),
          ],
        );
        return picture == null
            ? SafeArea(top: false, child: rows)
            : _ImageActionsSheet(
                imageBytes: picture.bytes,
                manga: manga,
                fileName: picture.name,
                footer: rows,
              );
      },
    );
  }

  /// Saves the picture of [data] where saved pictures are looked for.
  static Future<void> save(
    BuildContext context,
    UChapDataPreload data,
    Manga manga,
  ) async {
    final picture = await _pictureOf(context, data, manga);
    if (picture == null || !context.mounted) return;
    await _saveImage(context, picture.bytes, picture.name);
  }

  /// Hands the picture of [data] to another app.
  static Future<void> share(
    BuildContext context,
    UChapDataPreload data,
    Manga manga,
  ) async {
    final picture = await _pictureOf(context, data, manga);
    if (picture == null || !context.mounted) return;
    await _shareImage(context, picture.bytes, picture.name);
  }

  /// The picture of [data] and the name its file gets; null, saying so, where
  /// it can't be had.
  static Future<({Uint8List bytes, String name})?> _pictureOf(
    BuildContext context,
    UChapDataPreload data,
    Manga manga, {
    bool say = true,
  }) async {
    Uint8List? imageBytes;
    try {
      imageBytes = await data.getImageBytes;
    } on FileSystemException {
      // A download that lost its file: as a page not loaded yet.
    }
    if (!context.mounted) return null;
    if (imageBytes == null) {
      if (say) botToast(context.l10n.picture_not_available, second: 3);
      return null;
    }

    final chapterName = data.chapter?.name ?? '';
    final pageNumber = (data.index ?? 0) + 1;
    final name = "${manga.name} $chapterName - $pageNumber".replaceAll(
      RegExp(r'[\\/:*?"<>|\x00-\x1f]'),
      '_',
    );
    return (bytes: imageBytes, name: name);
  }

  static Future<void> _shareImage(
    BuildContext context,
    Uint8List imageBytes,
    String fileName,
  ) async {
    final ext = detectImageExtension(imageBytes);
    final mime = mimeTypeForImageExtension(ext);

    final box = context.findRenderObject() as RenderBox?;
    await shareOrCopy(
      ShareParams(
        files: [
          XFile.fromData(imageBytes, name: '$fileName$ext', mimeType: mime),
        ],
        sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
      ),
      fallbackName: '$fileName$ext',
    );
  }

  static Future<void> _saveImage(
    BuildContext context,
    Uint8List imageBytes,
    String fileName,
  ) async {
    // On iOS the page is saved to Photos, where people look for saved images.
    if (isIOS) {
      final l10n = context.l10n;
      final saved = await SavedPhotos.save(imageBytes);
      botToast(switch (saved) {
        'saved' => l10n.picture_saved,
        'denied' => l10n.photos_access_denied,
        _ => l10n.picture_not_saved,
      }, second: 3);
      return;
    }
    final l10n = context.l10n;
    try {
      final dir = await StorageProvider().getGalleryDirectory();
      if (dir == null) throw const FileSystemException('No gallery folder');
      final ext = detectImageExtension(imageBytes);
      final file = File(p.join(dir.path, "$fileName$ext"));
      await file.writeAsBytes(imageBytes, flush: true);
      botToast(l10n.picture_saved, second: 3);
    } catch (_) {
      botToast(l10n.picture_not_saved, second: 3);
    }
  }
}

class _ImageActionsSheet extends StatelessWidget {
  final Uint8List imageBytes;
  final Manga manga;
  final String fileName;
  final Widget footer;

  const _ImageActionsSheet({
    required this.imageBytes,
    required this.manga,
    required this.fileName,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return ImageActionsSheet(
      onSetCover: _setAsCover,
      onShare: (context) =>
          ImageActionsDialog._shareImage(context, imageBytes, fileName),
      onSave: (context) =>
          ImageActionsDialog._saveImage(context, imageBytes, fileName),
      footer: footer,
    );
  }

  Future<void> _setAsCover(BuildContext context) async {
    final confirmed = await confirmUseAsMangaCover(context);
    if (!confirmed || !context.mounted) return;
    await applyMangaCover(context, manga, imageBytes);
    if (context.mounted) Navigator.pop(context);
  }
}
