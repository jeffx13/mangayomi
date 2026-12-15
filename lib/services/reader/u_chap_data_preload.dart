import 'dart:io';
import 'dart:ui';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/reader/decoded_image_budget.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';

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

  /// Cached rendered dimensions (set after image first loads)
  double? loadedHeight;
  double? loadedWidth;

  /// The whole picture's size in pixels, once it is known: what it is cut by.
  Size? imageSize;

  /// Whether Retry was pressed on this page. Failing again, it offers to
  /// fetch the chapter's pages anew, for links that no longer work.
  bool retried = false;

  Image? _decodedImage;

  /// Cached decoded image for MinSubsamplingImage to avoid re-decoding on scroll.
  ///
  /// Bounded by [DecodedImageBudget]: when too many pages hold decoded pixels,
  /// the least recently used are released and re-decoded from the on-disk file
  /// when needed again. Callers keep the existing contract: dispose the old
  /// value yourself before assigning a new one (or null).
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

  /// Cached resolved local file path for SubsamplingScaleImageView to avoid resolving on scroll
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

  /// Identifies this page among its neighbours in a list or page view, for
  /// widget keys. The parts of a split page (the halves of a wide one, the
  /// slices of a tall one) share [index] and only differ by [srcRect]; the
  /// transition page after a chapter has no [index].
  String get widgetKey {
    final part = srcRect == null
        ? ''
        : '-${srcRect!.left.round()}-${srcRect!.top.round()}';
    return '${chapter?.id}-${index ?? "end"}$part';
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
