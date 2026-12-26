import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/player/providers/state_provider.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_color_editor.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_view.dart';
import 'package:mangayomi/modules/player/widgets/unified_settings_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// The subtitle's look, with a preview on black.
class SubtitleAppearanceWidget extends ConsumerStatefulWidget {
  final bool hasSubtitleTrack;

  /// Whether the style applies, without which there is nothing to set.
  final bool inUse;

  /// Where the colors are a tap further, what opens them.
  final VoidCallback? onColor;
  const SubtitleAppearanceWidget({
    super.key,
    required this.hasSubtitleTrack,
    this.inUse = true,
    this.onColor,
  });

  @override
  ConsumerState<SubtitleAppearanceWidget> createState() =>
      _SubtitleAppearanceWidgetState();
}

class _SubtitleAppearanceWidgetState
    extends ConsumerState<SubtitleAppearanceWidget> {
  var _colorTarget = SubtitleColorTarget.text;
  late TextEditingController _fontSizeController;
  final FocusNode _fontSizeFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final settings = ref.read(subtitleSettingsStateProvider);
    _fontSizeController = TextEditingController(
      text: '${settings.fontSize ?? 45}',
    );
    _fontSizeFocusNode.addListener(() {
      if (mounted && !_fontSizeFocusNode.hasFocus) {
        _commitFontSize(_fontSizeController.text);
      }
    });
  }

  @override
  void dispose() {
    _fontSizeController.dispose();
    _fontSizeFocusNode.dispose();
    super.dispose();
  }

  // A number pad has no Return key, so leaving the field commits it.
  void _commitFontSize(String text) {
    final val = int.tryParse(text);
    final current = ref.read(subtitleSettingsStateProvider).fontSize ?? 45;
    _updateFontSize(val ?? current);
  }

  void _updateFontSize(int value) {
    final clamped = value.clamp(10, 120);
    _change({'fontSize': clamped});
    _fontSizeController.text = '$clamped';
  }

  void _change(Map<String, Object> changes) => ref
      .read(subtitleSettingsStateProvider.notifier)
      .set(
        changedSubtitleSettings(
          ref.read(subtitleSettingsStateProvider),
          changes,
        ),
        true,
      );

  @override
  Widget build(BuildContext context) {
    final subSets = ref.watch(subtitleSettingsStateProvider);

    if (!_fontSizeFocusNode.hasFocus) {
      final currentSize = '${subSets.fontSize ?? 45}';
      if (_fontSizeController.text != currentSize) {
        _fontSizeController.text = currentSize;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!widget.hasSubtitleTrack)
            Container(
              margin: const EdgeInsets.fromLTRB(
                ShioriSpace.s16,
                ShioriSpace.s4,
                ShioriSpace.s16,
                ShioriSpace.s12,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: ShioriSpace.s12,
                vertical: ShioriSpace.s8,
              ),
              decoration: BoxDecoration(
                color: context.shiori.color.ink2,
                borderRadius: BorderRadius.circular(ShioriShape.card),
              ),
              child: Row(
                children: [
                  Icon(
                    Symbols.info_rounded,
                    size: 16,
                    color: context.shiori.color.fgMuted,
                  ),
                  const SizedBox(width: ShioriSpace.s8),
                  Expanded(
                    child: Text(
                      context.l10n.no_subtite_warning_message,
                      style: context.shiori.caption,
                    ),
                  ),
                ],
              ),
            ),

          const SubtitlePreview(),

          if (widget.inUse) ..._controls(context, subSets),
        ],
      ),
    );
  }

  List<Widget> _controls(
    BuildContext context,
    PlayerSubtitleSettings subSets,
  ) => [
    SettingsSectionLabel(context.l10n.font),
    SettingsStepperRow(
      label: context.l10n.font_size,
      controller: _fontSizeController,
      focusNode: _fontSizeFocusNode,
      suffix: ' pt',
      keyboardType: TextInputType.number,
      onDecrement: () {
        final current = subSets.fontSize ?? 45;
        _updateFontSize(current - 1);
      },
      onIncrement: () {
        final current = subSets.fontSize ?? 45;
        _updateFontSize(current + 1);
      },
    ),
    Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.text_style,
              style: context.shiori.text.row.copyWith(
                color: context.shiori.color.fg,
              ),
            ),
          ),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'bold',
                icon: const Icon(
                  Symbols.format_bold_rounded,
                  fill: 1,
                  size: 18,
                ),
                tooltip: context.l10n.bold,
              ),
              ButtonSegment(
                value: 'italic',
                icon: const Icon(
                  Symbols.format_italic_rounded,
                  fill: 1,
                  size: 18,
                ),
                tooltip: context.l10n.italic,
              ),
            ],
            selected: {
              if (subSets.useBold ?? true) 'bold',
              if (subSets.useItalic ?? false) 'italic',
            },
            emptySelectionAllowed: true,
            multiSelectionEnabled: true,
            showSelectedIcon: false,
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(ShioriShape.cover),
                ),
              ),
            ),
            onSelectionChanged: (selection) => _change({
              'useBold': selection.contains('bold'),
              'useItalic': selection.contains('italic'),
            }),
          ),
        ],
      ),
    ),

    if (widget.onColor case final onColor?)
      ShioriSettingRow(title: context.l10n.color, arrow: true, onTap: onColor)
    else ...[
      const SizedBox(height: ShioriSpace.s8),
      Divider(
        height: 1,
        color: context.shiori.color.hairline.withValues(alpha: 0.20),
      ),
      SettingsSectionLabel(context.l10n.color),
      SubtitleColorEditor(
        target: _colorTarget,
        onTarget: (target) => setState(() => _colorTarget = target),
      ),
    ],

    Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s12,
      ),
      child: Center(
        child: ShioriButton.quiet(
          icon: Symbols.restart_alt_rounded,
          label: context.l10n.reset,
          onPressed: () {
            ref.read(subtitleSettingsStateProvider.notifier).reset();
            _fontSizeController.text = '45';
            setState(() => _colorTarget = SubtitleColorTarget.text);
          },
        ),
      ),
    ),
  ];
}

/// The sample line as it will look, on the black of a video.
class SubtitlePreview extends ConsumerWidget {
  const SubtitlePreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(
      subtitleSettingsStateProvider.select((s) => s.fontSize ?? 45),
    );
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s4,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s12,
      ),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(ShioriShape.card),
      ),
      child: Center(
        child: Text(
          context.l10n.subtitle_preview_sample,
          style: subtitleTextStyle(ref)
              .copyWith(fontSize: (size * 0.45).clamp(14.0, 24.0)),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
