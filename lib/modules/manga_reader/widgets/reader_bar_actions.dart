import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/bar_buttons.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_mode_glyph.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_mode_picker.dart';
import 'package:mangayomi/modules/settings/reader/reader_screen.dart'
    show getReaderModeName;
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/modules/widgets/bar_buttons_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/screen_brightness.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// What the manga reader's buttons do. Those of a picture, the page's, are
/// null where it has none; [webView] for a title of one's own.
class MangaBarCalls {
  const MangaBarCalls({
    required this.chapters,
    required this.pages,
    required this.modePicked,
    required this.setDefaultMode,
    required this.useDefaultMode,
    required this.pageMode,
    required this.autoScroll,
    required this.lock,
    required this.settings,
    required this.bookmark,
    required this.savePage,
    required this.sharePage,
    required this.translate,
    this.webView,
  });

  final VoidCallback chapters;
  final VoidCallback pages;
  final ValueChanged<ReaderMode> modePicked;
  final ValueChanged<ReaderMode> setDefaultMode;
  final VoidCallback useDefaultMode;
  final VoidCallback pageMode;
  final VoidCallback autoScroll;
  final VoidCallback lock;
  final VoidCallback settings;
  final VoidCallback bookmark;
  final VoidCallback savePage;
  final VoidCallback sharePage;
  final VoidCallback translate;
  final VoidCallback? webView;
}

/// The reader's menu at the top: what can be done with the page, loading the
/// chapter anew, the buttons left out of the bar and where those are chosen.
List<ShioriMenuItem?> mangaBarMenu(
  BuildContext context, {
  required List<ShioriBarAction> actions,
  required BarButtons buttons,
  required VoidCallback pageOptions,
  required VoidCallback? refresh,
}) {
  final l10n = context.l10n;
  return [
    ShioriMenuItem(
      label: l10n.page_options,
      icon: Symbols.image_rounded,
      onSelected: pageOptions,
    ),
    if (refresh != null)
      ShioriMenuItem(
        label: l10n.refresh,
        icon: Symbols.refresh_rounded,
        onSelected: refresh,
      ),
    null,
    // The bookmark is beside the menu.
    ...buttons.menuOf([
      for (final a in actions)
        if (a.id != 'bookmark') a,
    ]),
    null,
    ShioriMenuItem(
      label: l10n.bar_buttons_title,
      icon: Symbols.view_column_rounded,
      onSelected: () => showBarButtonsSheet(context, BarOf.manga, actions),
    ),
  ];
}

/// Every button the manga reader has, for its bar and its menu. Sheets open
/// from [context], which has the app's colors also over a dark page.
List<ShioriBarAction> mangaBarActions(
  BuildContext context,
  WidgetRef ref, {
  required MangaBarCalls calls,
  required Manga manga,
  required ReaderMode mode,
  required ValueListenable<ReaderMode> currentMode,
  required bool doublePage,
  required bool autoScrolling,
  required bool bookmarked,
  required bool hasPages,
  required bool translating,
}) {
  final l10n = context.l10n;
  final crop = ref.watch(cropBordersStateProvider);

  Future<void> pickMode() => showShioriSheet<void>(
    context,
    builder: (sheetContext) => ValueListenableBuilder(
      valueListenable: currentMode,
      builder: (sheetContext, current, _) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(
              top: ShioriSpace.s8,
              bottom: ShioriSpace.s16,
            ),
            child: SeriesReaderModePicker(
              manga: manga,
              mode: current,
              onChanged: (value) {
                calls.modePicked(value);
                Navigator.pop(sheetContext);
              },
              onUseDefault: () {
                calls.useDefaultMode();
                Navigator.pop(sheetContext);
              },
              onSetDefault: () => calls.setDefaultMode(current),
            ),
          ),
        );
      },
    ),
  );

  return [
    ShioriBarAction(
      id: 'chapters',
      icon: const Icon(Symbols.format_list_numbered_rounded),
      label: l10n.chapters,
      onPressed: calls.chapters,
    ),
    ShioriBarAction(
      id: 'pages',
      icon: const Icon(Symbols.grid_view_rounded),
      label: l10n.bar_pages,
      tooltip: l10n.all_pages,
      onPressed: hasPages ? calls.pages : null,
    ),
    ShioriBarAction(
      id: 'mode',
      icon: ReaderModeGlyph(mode),
      label: l10n.bar_mode,
      tooltip: '${l10n.reading_mode} · ${getReaderModeName(mode, context)}',
      onPressed: () => unawaited(pickMode()),
    ),
    ShioriBarAction(
      id: 'crop',
      icon: const Icon(Symbols.crop_rounded),
      label: l10n.bar_crop,
      tooltip: l10n.crop_borders,
      on: crop,
      onPressed: () => ref.read(cropBordersStateProvider.notifier).set(!crop),
    ),
    ShioriBarAction(
      id: 'double',
      icon: const Icon(Symbols.menu_book_rounded),
      label: l10n.bar_double,
      tooltip: l10n.double_page,
      on: doublePage,
      onPressed: mode.isHorizontalContinuous ? null : calls.pageMode,
    ),
    // Where it runs.
    if (mode.isVerticalContinuous)
      ShioriBarAction(
        id: 'autoScroll',
        icon: const Icon(Symbols.swipe_up_rounded),
        label: l10n.bar_scroll,
        tooltip: l10n.auto_scroll,
        on: autoScrolling,
        onPressed: calls.autoScroll,
      ),
    ShioriBarAction(
      id: 'lock',
      icon: const Icon(Symbols.lock_open_rounded),
      label: l10n.lock,
      onPressed: calls.lock,
    ),
    ShioriBarAction(
      id: 'settings',
      icon: const Icon(Symbols.settings_rounded),
      label: l10n.settings,
      onPressed: calls.settings,
    ),
    if (readerOrientationSupported)
      ShioriBarAction(
        id: 'rotate',
        icon: const Icon(Symbols.screen_rotation_rounded),
        label: l10n.bar_rotate,
        tooltip: l10n.reader_orientation,
        onPressed: () => unawaited(pickReaderOrientation(context, ref)),
      ),
    if (ScreenBrightness.isSupported)
      ShioriBarAction(
        id: 'brightness',
        icon: const Icon(Symbols.brightness_6_rounded),
        label: l10n.brightness,
        tooltip: l10n.screen_brightness,
        onPressed: () => unawaited(showReaderBrightness(context)),
      ),
    ShioriBarAction(
      id: 'bookmark',
      icon: const Icon(Symbols.bookmark_rounded),
      label: l10n.bookmark,
      tooltip: bookmarked ? l10n.remove_bookmark : l10n.bookmark,
      on: bookmarked,
      onPressed: calls.bookmark,
    ),
    ShioriBarAction(
      id: 'savePage',
      icon: const Icon(Symbols.download_rounded),
      label: l10n.save,
      tooltip: l10n.bar_save_page,
      onPressed: calls.savePage,
    ),
    ShioriBarAction(
      id: 'share',
      icon: const Icon(Symbols.share_rounded),
      label: l10n.share,
      onPressed: calls.sharePage,
    ),
    if (calls.webView case final webView?)
      ShioriBarAction(
        id: 'webView',
        icon: const Icon(Symbols.public_rounded),
        label: l10n.bar_web,
        tooltip: l10n.webview,
        onPressed: webView,
      ),
    ShioriBarAction(
      id: 'translate',
      icon: const Icon(Symbols.translate_rounded),
      label: l10n.book_translate,
      tooltip: translating
          ? l10n.reader_show_original
          : l10n.reader_translate_page,
      on: translating,
      onPressed: calls.translate,
    ),
  ];
}
