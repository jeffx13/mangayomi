import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/migration/widgets/mass_migration_widgets.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// One source in the list to compare: the cover it has, who it is, and what it
/// has of the title.
class SourceMatchRow extends StatelessWidget {
  const SourceMatchRow({
    super.key,
    required this.source,
    required this.title,
    this.lines = const [],
    this.has,
    this.verdict,
    this.best = false,
    this.busy = false,
    this.autofocus = false,
    this.onTap,
  });

  final Source source;
  final MManga title;

  /// Muted, under the source's name.
  final List<String> lines;

  /// Marks [verdict] with a tick or a cross; no mark where null.
  final bool? has;
  final String? verdict;
  final bool best;
  final bool busy;
  final bool autofocus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final muted = tokens.caption;
    return Semantics(
      selected: best,
      child: Material(
        color: best ? c.chosen : Colors.transparent,
        child: InkWell(
          autofocus: autofocus,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s16,
              vertical: ShioriSpace.s8,
            ),
            child: Row(
              spacing: ShioriSpace.s12,
              children: [
                MassMigrationCover(
                  remoteItem: title,
                  source: source,
                  width: 48,
                  height: 72,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        '${source.name} · '
                        '${languageName(context, source.lang ?? '')}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.text.row.copyWith(color: c.fg),
                      ),
                      for (final line in lines)
                        Text(
                          line,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                      if (verdict case final verdict?)
                        Row(
                          spacing: ShioriSpace.s4,
                          children: [
                            if (has case final has?)
                              Icon(
                                has
                                    ? Symbols.check_rounded
                                    : Symbols.close_rounded,
                                size: tokens.scaled(16),
                                color: c.fg,
                              ),
                            Flexible(
                              child: Text(
                                verdict,
                                style: tokens.text.meta.copyWith(color: c.fg),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                if (busy)
                  const ShioriLoading.inline()
                else if (onTap != null)
                  const ShioriRowArrow(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
