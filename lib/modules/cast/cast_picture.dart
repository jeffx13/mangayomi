import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// What stands in the video's place while a TV has it: the episode's picture,
/// or else the title's cover, small.
class CastPicture extends ConsumerWidget {
  const CastPicture({super.key, required this.episode});

  final Chapter episode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final manga = episode.manga.value!;
    final web = ref.episodeDetail(manga, episode);
    final url = episodePicture(episode, manga, web).url;
    final own = url != null && url != manga.imageUrl;
    final image = own
        ? coverProvider(toImgUrl(url))
        : resolveCoverImage(manga, ref);
    final picture = Image(
      image: image,
      fit: own ? BoxFit.cover : BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    // Not watched yet, the frame would give it away.
    final hidden =
        own &&
        !(episode.isRead ?? false) &&
        ref.watch(blurUnwatchedPicturesStateProvider);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 420,
        maxHeight: own ? double.infinity : 220,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(ShioriShape.card),
        child: hidden
            ? AspectRatio(
                aspectRatio: 16 / 9,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: 12,
                    sigmaY: 12,
                    tileMode: TileMode.clamp,
                  ),
                  child: picture,
                ),
              )
            : own
            ? AspectRatio(aspectRatio: 16 / 9, child: picture)
            : picture,
      ),
    );
  }
}
