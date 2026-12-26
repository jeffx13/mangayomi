import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/reader/decoded_image_budget.dart';
import 'package:mangayomi/services/reader/page_ground.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/http/page_load_error.dart';

class UChapDataPreload {
  Chapter? chapter;
  Directory? directory;
  PageUrl? pageUrl;
  bool? isLocale;
  int? index;
  GetChapterPagesModel? chapterUrlModel;
  int? pageIndex;
  bool isTransitionPage;
  Chapter? nextChapter;
  String? mangaName;
  bool? isLastChapter;
  Rect? srcRect;

  /// The file this page is: one of a local folder, of an unpacked archive or
  /// of a download. Null for a page of the source's.
  String? localImagePath;

  double? loadedHeight;
  double? loadedWidth;

  /// The whole picture's size in pixels, once it is known: what it is cut by.
  Size? imageSize;

  /// Whether the picture moves, once its file has said so. It is drawn whole.
  bool animated = false;

  /// How often the page was fetched anew by hand: its views start over.
  int loads = 0;

  /// Whether Retry was pressed on this page. Failing again, it offers to
  /// fetch the chapter's pages anew, for links that no longer work.
  bool retried = false;

  /// Why the picture could not be loaded, and when, until it is asked for
  /// again.
  PageLoadError? failure;
  DateTime? failedAt;

  void fail(PageLoadError error, [DateTime? at]) {
    failure = error;
    failedAt = at ?? DateTime.now();
  }

  /// The ground the page reads best on, once worked out, and the file it was
  /// asked of.
  final ValueNotifier<PageGround?> ground = ValueNotifier(null);
  String? groundFile;

  /// Has the page's views load it again.
  final ValueNotifier<int> reload = ValueNotifier(0);

  void loadAgain() {
    failure = null;
    reload.value++;
  }

  Image? _decodedImage;

  // Held within [DecodedImageBudget]; dispose the old value before assigning.
  Image? get decodedImage {
    final image = _decodedImage;
    if (image != null) DecodedImageBudget.instance.touch(this);
    return image;
  }

  set decodedImage(Image? image) {
    _decodedImage = image;
    if (image == null) {
      DecodedImageBudget.instance.unregister(this);
    } else {
      DecodedImageBudget.instance.register(
        this,
        image.width * image.height * 4, // RGBA, 4 bytes per pixel
        _releaseDecodedImage,
      );
    }
  }

  /// Called by [DecodedImageBudget] to give the pixels back. Widgets showing
  /// this page hold their own clone, so they are unaffected.
  void _releaseDecodedImage() {
    _decodedImage?.dispose();
    _decodedImage = null;
  }

  String? resolvedFilePath;

  UChapDataPreload(
    this.chapter,
    this.directory,
    this.pageUrl,
    this.isLocale,
    this.index,
    this.chapterUrlModel,
    this.pageIndex, {
    this.isTransitionPage = false,
    this.nextChapter,
    this.mangaName,
    this.isLastChapter = false,
    this.srcRect,
    this.localImagePath,
  });

  /// A key for this page: the parts of a cut page differ only by [srcRect].
  String get widgetKey {
    final part = srcRect == null
        ? ''
        : '-${srcRect!.left.round()}-${srcRect!.top.round()}';
    final again = loads == 0 ? '' : '-$loads';
    return '${chapter?.id}-${index ?? "end"}$part$again';
  }

  /// This page again, cut to [rect] or whole, [size] in pixels.
  UChapDataPreload recut(Rect? rect, Size size) =>
      UChapDataPreload(
          chapter,
          directory,
          pageUrl,
          isLocale,
          index,
          chapterUrlModel,
          pageIndex,
          srcRect: rect,
          localImagePath: localImagePath,
        )
        ..resolvedFilePath = resolvedFilePath
        ..loadedWidth = size.width
        ..loadedHeight = size.height
        ..imageSize = rect == null ? size : null;

  UChapDataPreload.transition({
    required Chapter currentChapter,
    required this.nextChapter,
    required String this.mangaName,
    required int this.pageIndex,
    this.isLastChapter = false,
  }) : chapter = currentChapter,
       isTransitionPage = true,
       directory = null,
       pageUrl = null,
       isLocale = null,
       index = null,
       chapterUrlModel = null,
       srcRect = null,
       localImagePath = null;
}
