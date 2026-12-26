import 'package:mangayomi/modules/novel_reader/utils/novel_progress.dart';
import 'package:mangayomi/modules/reader_common/other_places.dart';
import 'package:mangayomi/modules/reader_common/widgets/other_place_offer.dart';
import 'package:mangayomi/services/sync/pulled_places.dart';
import 'package:material_ui/material_ui.dart';

/// The reader without a web view: the chapter is opened again, where it was
/// left, [shown] of the way in.
PlaceOffer? textPlaceOffer(
  BuildContext context,
  PulledPlace place, {
  required int? chapterId,
  required double shown,
}) {
  if (place.chapterId != chapterId) return otherChapterOffer(context, place);
  final there = savedFraction(place.lastPageRead);
  final percent = (there * 100).round();
  if (percent == 0 || percent == (shown * 100).round()) return null;
  return (
    place: '$percent%',
    go: () => otherChapterOffer(context, place)?.go(),
    back: null,
    backTo: null,
  );
}
