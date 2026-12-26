import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/player/providers/state_provider.dart';
import 'package:mangayomi/modules/player/utils/video_filters.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// [onApply] changes the video as a slider moves; the value is kept.
class VideoFiltersSection extends ConsumerWidget {
  const VideoFiltersSection({
    super.key,
    required this.available,
    required this.onApply,
  });

  /// The adjustments this player's output can show; the others are left out.
  final List<VideoFilter> available;
  final void Function(VideoFilter filter, int value) onApply;

  static String label(AppLocalizations l10n, VideoFilter filter) =>
      switch (filter) {
        VideoFilter.brightness => l10n.brightness,
        VideoFilter.contrast => l10n.video_filter_contrast,
        VideoFilter.saturation => l10n.video_filter_saturation,
        VideoFilter.gamma => l10n.video_filter_gamma,
        VideoFilter.hue => l10n.video_filter_hue,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filters = ref.watch(videoFiltersStateProvider);
    final notifier = ref.read(videoFiltersStateProvider.notifier);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final filter in available)
            ShioriSliderRow(
              inline: true,
              title: label(l10n, filter),
              value: filters[filter]!.toDouble(),
              min: VideoFilter.min.toDouble(),
              max: VideoFilter.max.toDouble(),
              divisions: VideoFilter.max - VideoFilter.min,
              valueLabel: (v) => '${v.round()}',
              onChanged: (v) {
                notifier.set(filter, v.round());
                onApply(filter, v.round());
              },
              onChangeEnd: (_) => notifier.save(),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
              child: TextButton(
                onPressed: available.every((filter) => filters[filter] == 0)
                    ? null
                    : () {
                        notifier.reset();
                        for (final filter in VideoFilter.values) {
                          onApply(filter, 0);
                        }
                      },
                child: Text(l10n.reset),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Software output gets no adjustments from mpv; under the controls, which
/// keep their colors.
class SoftwareVideoFilterLayer extends ConsumerWidget {
  const SoftwareVideoFilterLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matrix = softwareVideoFilterMatrix(
      ref.watch(videoFiltersStateProvider),
    );
    if (matrix == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: ClipRect(
        child: BackdropFilter(
          filter: ColorFilter.matrix(matrix),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
