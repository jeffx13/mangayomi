import 'package:mangayomi/modules/player/lines/lines_panel.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/widgets/picture_panel.dart';
import 'package:mangayomi/modules/settings/learning/learning_screen.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Learning's switches for videos, under the picture, so that one sees what
/// each does, and the way to all lines of the subtitle.
class LearningPanel extends StatefulWidget {
  const LearningPanel({super.key, required this.lines, required this.delay});

  final PlayerLines lines;

  /// The subtitles' delay in milliseconds, which the lines can set.
  final TextEditingController delay;

  @override
  State<LearningPanel> createState() => _LearningPanelState();
}

class _LearningPanelState extends State<LearningPanel> {
  bool _all = false;

  @override
  Widget build(BuildContext context) => _all
      ? LinesPanel(
          lines: widget.lines,
          delay: widget.delay,
          onBack: () => setState(() => _all = false),
        )
      : PicturePanel(
          title: context.l10n.learning,
          children: [
            const VideoLearningRows(),
            ShioriSettingRow(
              title: context.l10n.learning_all_lines,
              arrow: true,
              onTap: () => setState(() => _all = true),
            ),
          ],
        );
}
