import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/widgets/deferred_cover_image.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

class ActivityCover extends ConsumerWidget {
  const ActivityCover(this.manga, {super.key, this.onTap, this.chosen = false});

  final Manga manga;

  final VoidCallback? onTap;

  final bool chosen;

  static const width = 38.0, height = 55.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.shiori.color;
    return Padding(
      // The lines stand apart by the cover's own margin.
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s4),
      child: ShioriThumbnail(
        width: width,
        height: height,
        semanticLabel: onTap == null ? null : manga.name,
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DeferredCoverImage(
              width: width,
              height: height,
              builder: (context) => Image(
                image: resolveCoverImage(manga, ref, line: true),
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            if (chosen)
              ColoredBox(
                color: c.accent.withValues(alpha: Alphas.secondary),
                child: Icon(Symbols.check_rounded, color: c.onAccent),
              ),
          ],
        ),
      ),
    );
  }
}
