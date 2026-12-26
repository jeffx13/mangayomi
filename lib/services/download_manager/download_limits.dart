import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/downloads_by_title.dart';

/// What holds back the downloads that were queued by themselves.
enum DownloadHold { hours, room }

/// Set while some of them wait for their hours, or for room.
final downloadHold = ValueNotifier<DownloadHold?>(null);

const defaultDownloadsFrom = 60, defaultDownloadsTo = 7 * 60;

/// The minute of the day downloads may start by themselves from and until.
(int, int) downloadHours(Settings settings) => (
  settings.downloadHoursFrom ?? defaultDownloadsFrom,
  settings.downloadHoursTo ?? defaultDownloadsTo,
);

bool withinDownloadHours(Settings settings, DateTime now) {
  if (!(settings.downloadAtHoursOnly ?? false)) return true;
  final (from, to) = downloadHours(settings);
  final minute = now.hour * 60 + now.minute;
  return from == to ||
      (from < to
          ? minute >= from && minute < to
          : minute >= from || minute < to);
}

/// The next time of day [downloadHours] begin after [now].
DateTime nextDownloadHour(Settings settings, DateTime now) {
  final (from, _) = downloadHours(settings);
  final today = DateTime(now.year, now.month, now.day, from ~/ 60, from % 60);
  return today.isAfter(now)
      ? today
      : DateTime(now.year, now.month, now.day + 1, from ~/ 60, from % 60);
}

/// The room for downloads in bytes; 0 for no limit.
int downloadRoom(Settings settings) =>
    (settings.downloadRoomGb ?? 0) * 1000 * 1000 * 1000;

(String, Future<int>)? _measured;

/// What the finished downloads take, measured anew once others are finished.
Future<int> downloadsUsedBytes() {
  // Not one still ending, which downloadedTitles leaves out: it would stay
  // uncounted until another finishes.
  final finished = [
    for (final record in downloadRepository.getCompleted())
      if (!isDownloadScheduled(record.id)) record.id!,
  ]..sort();
  final key = finished.join(',');
  if (_measured case (final of, final bytes) when of == key) return bytes;
  final bytes = measureDownloads(downloadedTitles())
      .then((found) => downloadBytes(found.values));
  _measured = (key, bytes);
  bytes.ignore();
  return bytes;
}

Future<bool> isDownloadRoomFull() async {
  final room = downloadRoom(settingsRepository.current);
  return room > 0 && await downloadsUsedBytes() >= room;
}

/// What a download queued by itself must wait for now.
Future<DownloadHold?> downloadHoldNow({DateTime? now}) async {
  if (!withinDownloadHours(settingsRepository.current, now ?? DateTime.now())) {
    return DownloadHold.hours;
  }
  return await isDownloadRoomFull() ? DownloadHold.room : null;
}
