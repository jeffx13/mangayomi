import 'dart:io';
import 'dart:typed_data';

import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/widgets/image_actions_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/saved_photos.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/manga_cover_actions.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as path;
import 'package:share_plus/share_plus.dart';
import 'package:shiori/shiori.dart';

/// Opens the screenshot action sheet (save to gallery, share, or set as series
/// cover) for the current frame of [player].
Future<void> showAnimeShareScreenshotActions(
  BuildContext sheetContext, {
  required Player player,
  required Chapter episode,
  required Duration currentPosition,
  required bool Function() includeSubtitles,
  required ValueChanged<bool> onIncludeSubtitlesChanged,
}) async {
  Future<Uint8List?> screenshot() {
    final included = includeSubtitles();
    Future<Uint8List?> take() => player.screenshot(
      format: "image/png",
      includeLibassSubtitles: included,
    );
    final lines = included ? PlayerLines.of(player) : null;
    return lines == null ? take() : lines.drawnByMpv(take);
  }

  final name = screenshotFileName(
    episode.manga.value!.name,
    episode.name,
    currentPosition,
  );
  await showShioriSheet<void>(
    sheetContext,
    builder: (context) => ImageActionsSheet(
      onSetCover: (context) async {
        final imageBytes = await screenshot();
        if (!context.mounted) return;
        final confirmed = await confirmUseAsMangaCover(context);
        if (!confirmed || !context.mounted) return;
        await applyMangaCover(context, episode.manga.value!, imageBytes);
        if (context.mounted) Navigator.pop(context);
      },
      onShare: (context) async {
        try {
          final imageBytes = await screenshot();
          if (imageBytes == null) throw StateError('no frame');
          if (!context.mounted) return;
          final box = context.findRenderObject() as RenderBox?;
          await shareOrCopy(
            ShareParams(
              files: [
                XFile.fromData(imageBytes, name: name, mimeType: 'image/png'),
              ],
              sharePositionOrigin: box == null
                  ? null
                  : box.localToGlobal(Offset.zero) & box.size,
            ),
            fallbackName: name,
          );
        } catch (e, stack) {
          recordError(e, stack: stack, source: 'screenshot_share');
          if (context.mounted) botToast(context.l10n.picture_not_saved);
        }
      },
      onSave: (context) async {
        final l10n = context.l10n;
        try {
          final imageBytes = await screenshot();
          if (imageBytes == null) throw StateError('no frame');
          // On iOS the picture goes to Photos, where people look for it.
          if (isIOS) {
            final saved = await SavedPhotos.save(imageBytes);
            botToast(switch (saved) {
              'saved' => l10n.picture_saved_to_photos,
              'denied' => l10n.photos_access_denied,
              _ => l10n.picture_not_saved,
            }, second: 3);
            return;
          }
          final dir = await StorageProvider().getGalleryDirectory();
          await File(path.join(dir!.path, "$name.png"))
              .writeAsBytes(imageBytes, flush: true);
          botToast(l10n.picture_saved, second: 3);
        } catch (e, stack) {
          recordError(e, stack: stack, source: 'screenshot_save');
          botToast(l10n.picture_not_saved);
        }
      },
      footer: StatefulBuilder(
        builder: (context, setSheetState) => ShioriSwitchRow(
          title: context.l10n.include_subtitles,
          value: includeSubtitles(),
          onChanged: (value) {
            onIncludeSubtitlesChanged(value);
            setSheetState(() {});
          },
        ),
      ),
    ),
  );
}

/// The saved picture's name: the title and episode as they are, with only
/// what a file name cannot hold replaced, then the position as hh-mm-ss.
String screenshotFileName(String? title, String? episode, Duration position) {
  String two(int n) => n.toString().padLeft(2, '0');
  final stamp =
      '${two(position.inHours)}-${two(position.inMinutes % 60)}-'
      '${two(position.inSeconds % 60)}';
  return '$title $episode - $stamp'.replaceAll(
    RegExp(r'[\\/:*?"<>|\x00-\x1f]'),
    '_',
  );
}
