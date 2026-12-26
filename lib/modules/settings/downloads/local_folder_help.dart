import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Shows how a folder is laid out to be read as a library.
void showLocalFolderHelp(BuildContext context) {
  final data = (
    "LocalFolder",
    [
      (
        "MangaName",
        [
          ("cover.jpg", Symbols.image_rounded),
          (
            "Chapter1",
            [
              ("Page1.jpg", Symbols.image_rounded),
              ("Page2.jpeg", Symbols.image_rounded),
              ("Page3.png", Symbols.image_rounded),
              ("Page4.webp", Symbols.image_rounded),
            ],
          ),
          ("Chapter2.cbz", Symbols.folder_zip_rounded),
          ("Chapter3.zip", Symbols.folder_zip_rounded),
          ("Chapter4.cbt", Symbols.folder_zip_rounded),
          ("Chapter5.tar", Symbols.folder_zip_rounded),
        ],
      ),
      (
        "AnimeName",
        [
          ("cover.jpg", Symbols.image_rounded),
          ("Episode1.mp4", Symbols.video_file_rounded),
          (
            "Episode1_subtitles",
            [
              ("en.srt", Symbols.subtitles_rounded),
              ("de.srt", Symbols.subtitles_rounded),
            ],
          ),
          ("Episode2.mov", Symbols.video_file_rounded),
          ("Episode3.avi", Symbols.video_file_rounded),
          ("Episode4.flv", Symbols.video_file_rounded),
          ("Episode5.wmv", Symbols.video_file_rounded),
          ("Episode6.mpeg", Symbols.video_file_rounded),
          ("Episode7.mkv", Symbols.video_file_rounded),
        ],
      ),
      (
        "NovelName",
        [
          ("cover.jpg", Symbols.image_rounded),
          ("NovelName.epub", Symbols.book_rounded),
          ("Novel.txt", Symbols.book_rounded),
        ],
      ),
    ],
  );

  Widget buildSubFolder((String, dynamic) data, int level) {
    if (data.$2 is List) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                for (int i = 1; i < level; i++)
                  const WidgetSpan(child: SizedBox(width: ShioriSpace.s24)),
                if (level > 0)
                  WidgetSpan(
                    child: Icon(
                      Symbols.subdirectory_arrow_right_rounded,
                      fill: 1,
                    ),
                  ),
                WidgetSpan(child: Icon(Symbols.folder_rounded, fill: 1)),
                const WidgetSpan(child: SizedBox(width: ShioriSpace.s4)),
                TextSpan(text: data.$1),
              ],
            ),
          ),
          ...(data.$2 as List<(String, dynamic)>).map(
            (e) => buildSubFolder(e, level + 1),
          ),
        ],
      );
    }
    return Text.rich(
      TextSpan(
        children: [
          for (int i = 1; i < level; i++)
            const WidgetSpan(child: SizedBox(width: ShioriSpace.s24)),
          if (level > 0)
            WidgetSpan(
              child: Icon(Symbols.subdirectory_arrow_right_rounded, fill: 1),
            ),
          WidgetSpan(child: Icon(data.$2 as IconData)),
          const WidgetSpan(child: SizedBox(width: ShioriSpace.s4)),
          TextSpan(text: data.$1),
        ],
      ),
    );
  }

  showDialog(
    context: context,
    builder: (context) => ShioriDialog(
      title: context.l10n.local_folder_structure,
      // As tall as the tree, up to six tenths of the screen.
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.width(0.6),
          maxHeight: context.height(0.6),
        ),
        child: SingleChildScrollView(child: buildSubFolder(data, 0)),
      ),
      actions: [
        ShioriButton.quiet(
          label: MaterialLocalizations.of(context).closeButtonLabel,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}
