import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/manga_reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/reader_common/widgets/chapter_transition_page.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';

/// The page between two chapters; [data] is one.
class TransitionView extends ConsumerWidget {
  const TransitionView({super.key, required this.data, this.inStrip = false});

  final UChapDataPreload data;

  /// A screen tall in a vertical strip; the title's end may need more.
  final bool inStrip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ChapterTransitionPage(
      currentChapter: data.chapter!,
      nextChapter: data.nextChapter,
      mangaName: data.mangaName ?? '',
      readerMode: ref
          .read(readerControllerProvider(chapter: data.chapter!).notifier)
          .getReaderMode(),
    );
    if (!inStrip) return page;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: context.height(1),
        maxHeight: data.nextChapter == null
            ? double.infinity
            : context.height(1),
      ),
      child: page,
    );
  }
}
