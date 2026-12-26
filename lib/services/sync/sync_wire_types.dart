import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

ItemType itemTypeFromWire(String value) =>
    ItemType.values[wireItemTypes.indexOf(value)];
Status statusFromWire(String? value) =>
    value == null ? Status.unknown : Status.values[wireStatuses.indexOf(value)];
TrackStatus trackStatusFromWire(String? value) => value == null
    ? TrackStatus.reading
    : TrackStatus.values[wireTrackStatuses.indexOf(value)];
