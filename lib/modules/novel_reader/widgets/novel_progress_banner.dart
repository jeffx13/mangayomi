import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/novel_reader/novel_pages.dart';
import 'package:mangayomi/modules/novel_reader/novel_place.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_html_content.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

class NovelProgressBanner extends StatelessWidget {
  const NovelProgressBanner({
    super.key,
    required this.place,
    required this.pages,
    required this.paged,
    required this.isDouble,
  });

  final NovelPlace place;
  final NovelPages pages;
  final bool paged;
  final bool isDouble;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<double>(
      stream: place.rebuild.stream,
      builder: (context, _) {
        return Consumer(
          builder: (context, ref, child) {
            final background = ref.watch(novelReaderThemeStateProvider);
            final text = ref.watch(novelReaderTextColorStateProvider);
            final pagination = pages.pagination;
            final String label;
            if (paged && pagination != null && pagination.pageCount > 0) {
              label = isDouble
                  ? pagination.pageLabelForSpread(pages.current)
                  : pagination.pageLabelForIndex(pages.current);
            } else {
              label = '${(place.fraction * 100).toInt()} %';
            }
            return Row(
              children: [
                Expanded(
                  child: Container(
                    color: parseNovelColor(background),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(ShioriSpace.s4),
                        child: Text(
                          label,
                          style: TextStyle(
                            color: parseNovelColor(text),
                            fontSize: context.shiori.text.row.fontSize,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
