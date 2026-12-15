import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/in_library_badge.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/widgets/bottom_text_widget.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/headers.dart';

/// A search-result cover card, of the global search and the migration's:
/// focusable and TV-navigable, it watches the library for a live match with
/// [manga], and calls [onActivate] on tap or the TV select key.
class GlobalSearchResultCard extends ConsumerStatefulWidget {
  final MManga manga;
  final Source source;

  /// The cover's.
  final double width, height;
  final EdgeInsetsGeometry padding;

  /// Whether a title of this name counts as in the library whatever source it
  /// is from, or only [source]'s own.
  final bool anySource;
  final bool autofocus;
  final VoidCallback onActivate;
  final VoidCallback? onLongPress;

  const GlobalSearchResultCard({
    super.key,
    required this.manga,
    required this.source,
    required this.width,
    required this.height,
    required this.padding,
    required this.onActivate,
    this.onLongPress,
    this.anySource = false,
    this.autofocus = false,
  });

  @override
  ConsumerState<GlobalSearchResultCard> createState() =>
      _GlobalSearchResultCardState();
}

class _GlobalSearchResultCardState extends ConsumerState<GlobalSearchResultCard>
    with AutomaticKeepAliveClientMixin<GlobalSearchResultCard> {
  bool _focused = false;
  late Stream<List<Manga>> _inLibrary = _watch();

  Stream<List<Manga>> _watch() => widget.anySource
      ? mangaRepository.watchFavoritesByItemTypeAndName(
          widget.source.itemType,
          // As it is saved.
          widget.manga.name?.trim(),
        )
      : mangaRepository.watchByLangNameSource(
          widget.source.lang,
          widget.manga.name?.trim(),
          widget.source.name,
        );

  @override
  void didUpdateWidget(GlobalSearchResultCard old) {
    super.didUpdateWidget(old);
    if (old.source.lang != widget.source.lang ||
        old.source.name != widget.source.name ||
        old.source.itemType != widget.source.itemType ||
        old.manga.name != widget.manga.name) {
      _inLibrary = _watch();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tokens = context.shiori;
    // A bare GestureDetector never takes focus, so on a remote these covers
    // were unreachable: the only focusable things on the screen were the source
    // headers, and the d-pad could never get down into the results. Focus also
    // scrolls the card into view, and ensureVisible walks every enclosing
    // scrollable, so it moves the horizontal strip and the source list both.
    return Focus(
      autofocus: widget.autofocus,
      onFocusChange: (f) {
        setState(() => _focused = f);
        if (f && context.mounted && Scrollable.maybeOf(context) != null) {
          Scrollable.ensureVisible(
            context,
            alignment: 0.5,
            duration: ShioriMotion.standard,
            curve: Curves.easeOut,
          );
        }
      },
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent && tvIsSelectKey(event.logicalKey)) {
          widget.onActivate();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      // The padding sits outside the scale deliberately: it is the room the
      // focused cover grows into. Inside, it would scale along with the card
      // and buy nothing, which is why the block had to be stretched before.
      child: Padding(
        padding: widget.padding,
        child: AnimatedContainer(
          duration: ShioriMotion.fast,
          curve: Curves.easeOut,
          // Matches the library cover: accent ring plus a slight lift.
          transform: Matrix4.identity()
            ..scaleByDouble(
              _focused ? 1.06 : 1.0,
              _focused ? 1.06 : 1.0,
              _focused ? 1.06 : 1.0,
              1,
            ),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ShioriShape.cover),
            border: Border.all(
              color: _focused ? tokens.color.accentInk : Colors.transparent,
              width: 2,
            ),
          ),
          child: GestureDetector(
            onTap: widget.onActivate,
            onLongPress: widget.onLongPress,
            child: StreamBuilder(
              stream: _inLibrary,
              builder: (context, snapshot) {
                final found = snapshot.data ?? const <Manga>[];
                final matched =
                    found.firstWhereOrNull(
                      (m) =>
                          m.lang == widget.source.lang &&
                          m.source == widget.source.name,
                    ) ??
                    found.firstOrNull;
                final inLibrary = matched?.favorite ?? false;
                return SizedBox(
                  width: widget.width,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(ShioriShape.cover),
                        child: SizedBox(
                          width: widget.width,
                          height: widget.height,
                          // The tile shows while its picture loads, and when
                          // there is none.
                          child: ColoredBox(
                            color: tokens.color.ink2,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                _cover(context, matched),
                                if (inLibrary) ...[
                                  // A light veil and a label, so the cover
                                  // stays recognisable.
                                  const ColoredBox(color: inLibraryVeil),
                                  const PositionedDirectional(
                                    top: ShioriSpace.s8,
                                    start: ShioriSpace.s8,
                                    child: InLibraryBadge(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      BottomTextWidget(
                        fontSize: tokens.text.meta.fontSize,
                        text: widget.manga.name!,
                        isLoading: true,
                        textColor: tokens.color.fg,
                        isComfortableGrid: true,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _cover(BuildContext context, Manga? matched) {
    if (matched?.customCoverImage case final custom?) {
      return Image.memory(
        custom as Uint8List,
        fit: BoxFit.cover,
        cacheWidth: (widget.width * MediaQuery.devicePixelRatioOf(context))
            .round(),
      );
    }
    return cachedNetworkImage(
      headers: ref.watch(
        headersProvider(
          source: widget.source.name!,
          lang: widget.source.lang!,
          sourceId: widget.source.id,
        ),
      ),
      imageUrl: toImgUrl(
        matched?.customCoverFromTracker ??
            matched?.imageUrl ??
            widget.manga.imageUrl ??
            "",
      ),
      width: widget.width,
      height: widget.height,
      fit: BoxFit.cover,
    );
  }

  @override
  bool get wantKeepAlive => true;
}
