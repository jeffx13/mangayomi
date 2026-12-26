import 'package:flutter/foundation.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';

/// What is known of a running download beyond the share its record keeps:
/// pages or parts done of how many, the bytes, and how fast they come.
typedef DownloadLive = ({
  int done,
  int total,
  int? bytes,
  int? totalBytes,
  double? speed,
});

final downloadLive = ValueNotifier<Map<int, DownloadLive>>(const {});

/// Where each speed was last measured from.
final _marks = <int, ({DateTime at, int bytes})>{};

/// Takes in [progress] of the download [id].
void noteDownloadProgress(int id, DownloadProgress progress, {DateTime? now}) {
  final at = now ?? DateTime.now();
  final bytes = progress.bytes;
  var speed = downloadLive.value[id]?.speed;
  if (bytes != null) {
    final mark = _marks[id];
    final since = mark == null
        ? null
        : at.difference(mark.at).inMilliseconds / 1000;
    // Fewer bytes or a long silence: it was stopped and started again.
    if (mark == null || bytes < mark.bytes || since! > 10) {
      _marks[id] = (at: at, bytes: bytes);
      speed = null;
    } else if (since >= 1) {
      speed = (bytes - mark.bytes) / since;
      _marks[id] = (at: at, bytes: bytes);
    }
  }
  downloadLive.value = {
    ...downloadLive.value,
    id: (
      done: progress.completed,
      total: progress.total,
      bytes: bytes,
      totalBytes: progress.totalBytes,
      speed: speed,
    ),
  };
}

/// Once the download [id] stops running.
void forgetDownloadProgress(int id) {
  _marks.remove(id);
  if (!downloadLive.value.containsKey(id)) return;
  downloadLive.value = {...downloadLive.value}..remove(id);
}
