import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga_reader/widgets/color_filter_widget.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/min_subsampling_image_view.dart';
import 'package:mangayomi/modules/manga_reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/subsampling_scale_image_view.dart';

class ImageViewVertical extends ConsumerWidget {
  final UChapDataPreload data;
  final Function(UChapDataPreload data) onLongPressData;
  final bool isHorizontal;
  final Widget? Function(SubsamplingImageState)? loadStateChanged;
  final int rotation;
  final Function(double width, double height)? onImageLoaded;
  final bool Function(double width, double height)? onImageSize;

  const ImageViewVertical({
    super.key,
    required this.data,
    required this.onLongPressData,
    required this.isHorizontal,
    this.loadStateChanged,
    this.rotation = 0,
    this.onImageLoaded,
    this.onImageSize,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (colorBlendMode, color) = chapterColorFIlterValues(context, ref);
    final cropBorders = ref.watch(cropBordersStateProvider);

    final imageWidget = MinSubsamplingImage(
      data: data,
      fit: getBoxFit(ref.watch(scaleTypeStateProvider)),
      color: color,
      colorBlendMode: colorBlendMode,
      cropBorders: cropBorders,
      isHorizontal: isHorizontal,
      loadStateChanged: loadStateChanged,
      rotation: rotation,
      onImageLoaded: onImageLoaded,
      onImageSize: onImageSize,
    );

    return applyReaderColorFilter(
      GestureDetector(
        onLongPress: () => onLongPressData.call(data),
        onSecondaryTap: () => onLongPressData.call(data),
        child: imageWidget,
      ),
      ref,
    );
  }
}
