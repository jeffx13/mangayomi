import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/reader_common/widgets/read_next_row.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// What to watch after the last episode of [manga], over the player until
/// closed. Nothing where there is nothing to say.
class SeriesEndCard extends StatelessWidget {
  const SeriesEndCard({
    super.key,
    required this.manga,
    required this.onOpen,
    required this.onClose,
  });

  final Manga manga;
  final ValueChanged<Chapter> onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => ReadNextRow(
    margin: ShioriSpace.s16 + ShioriSpace.s12,
    after: manga,
    onOpen: onOpen,
    frame: (content) => Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(ShioriSpace.s16),
        child: Material(
          color: context.shiori.color.ink1,
          borderRadius: BorderRadius.circular(ShioriShape.card),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpace.s12,
              0,
              ShioriSpace.s12,
              ShioriSpace.s16,
            ),
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: IconButton(
                      tooltip: context.l10n.close,
                      onPressed: onClose,
                      icon: const Icon(Symbols.close_rounded),
                    ),
                  ),
                  content,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
