import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/headers.dart';

/// Its own widget, so that scrolling rebuilds nothing else.
class DetailBanner extends ConsumerWidget {
  final Manga manga;
  final NotifierProvider<Notifier<double>, double> offsetProvider;

  const DetailBanner({
    super.key,
    required this.manga,
    required this.offsetProvider,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Positioned(
      top: 0,
      child: ref.watch(offsetProvider.select((val) => val == 0.0))
          ? Stack(
              children: [
                manga.customCoverImage != null
                    ? Image(
                        image: customCoverThumbnail(manga),
                        width: context.width(1),
                        height: 300,
                        fit: BoxFit.cover,
                      )
                    // Decoded at the banner's height, not the cover's.
                    : cachedNetworkImage(
                        headers: manga.isLocalArchive!
                            ? null
                            : ref.watch(
                                headersProvider(
                                  source: manga.source!,
                                  lang: manga.lang!,
                                  sourceId: manga.sourceId,
                                ),
                              ),
                        imageUrl: toImgUrl(
                          manga.customCoverFromTracker ?? manga.imageUrl ?? "",
                        ),
                        width: context.width(1),
                        height: 300,
                        fit: BoxFit.cover,
                        errorWidget: const SizedBox.shrink(),
                      ),
                Stack(
                  children: [
                    Column(
                      children: [
                        Container(
                          width: context.width(1),
                          height: AppBar().preferredSize.height,
                          color: context.isTablet
                              ? context.shiori.color.ink0
                              : context.shiori.color.ink0.withValues(
                                  alpha: 0.9,
                                ),
                        ),
                        Container(
                          width: context.width(1),
                          height: 465,
                          color: context.isTablet
                              ? context.shiori.color.ink0
                              : context.shiori.color.ink0.withValues(
                                  alpha: 0.9,
                                ),
                        ),
                      ],
                    ),
                    Positioned(
                      bottom: 0,
                      child: Container(
                        width: context.width(1),
                        height: 100,
                        color: context.shiori.color.ink0,
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Container(),
    );
  }
}
