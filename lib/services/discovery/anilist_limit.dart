import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' show Response;
import 'package:mangayomi/services/discovery/service_availability.dart';

/// AniList lets some 30 requests a minute through, the app's all together:
/// what can wait leaves this many to whoever waits for an answer.
const _kept = 12;

/// Even a refusal comes within a second, so anything near this is a hang.
const _patience = Duration(seconds: 15);

/// When AniList lets the next request through, for showing the wait.
final anilistResumes = ValueNotifier<DateTime?>(null);

DateTime? _othersResume;
int _urgent = 0;

final _canWaitKey = Object();

/// Lets everything else asked of AniList go before what [body] asks.
Future<T> whenAnilistIsFree<T>(Future<T> Function() body) =>
    runZoned(body, zoneValues: {_canWaitKey: true});

@visibleForTesting
void clearAnilistLimit() => anilistResumes.value = _othersResume = null;

/// Sends within AniList's limit; fails where that takes over [longest].
Future<Response> askAnilist(
  Future<Response> Function() send, {
  Duration longest = const Duration(seconds: 90),
}) async {
  final canWait = Zone.current[_canWaitKey] == true;
  if (!canWait) _urgent++;
  try {
    for (var tries = 1; ; tries++) {
      await _turn(canWait: canWait, longest: longest);
      final answer = await send().timeout(_patience);
      _heed(answer);
      if (answer.statusCode != 429 || tries == 3) return answer;
    }
  } on TimeoutException {
    throw ServiceAvailability.markDown(
      DiscoveryService.anilist,
      'did not answer within ${_patience.inSeconds}s',
      cooldown: const Duration(minutes: 2),
    );
  } finally {
    if (!canWait) _urgent--;
  }
}

Future<void> _turn({required bool canWait, required Duration longest}) async {
  DateTime? waited;
  while (true) {
    final until = [
      ?anilistResumes.value,
      if (canWait) ?_othersResume,
    ].maxOrNull;
    final wait = until == null || until == waited
        ? Duration.zero
        : until.difference(DateTime.now());
    if (wait > Duration.zero) {
      if (!canWait && wait > longest) {
        throw Exception('AniList is rate limiting requests, try again shortly');
      }
      waited = until;
      await Future<void>.delayed(wait);
    } else if (canWait && _urgent > 0) {
      await Future<void>.delayed(const Duration(seconds: 1));
    } else {
      return;
    }
  }
}

/// AniList states what is left of the minute, `-Reset` in seconds since 1970.
void _heed(Response answer) {
  int? header(String name) => int.tryParse(answer.headers[name] ?? '');
  DateTime after(int seconds) => DateTime.now().add(Duration(seconds: seconds));
  final left = header('x-ratelimit-remaining');
  if (answer.statusCode == 429) {
    anilistResumes.value = after(header('retry-after') ?? 60);
  } else if (left == 0) {
    final reset = header('x-ratelimit-reset');
    anilistResumes.value = reset == null
        ? after(60)
        : DateTime.fromMillisecondsSinceEpoch(reset * 1000);
  }
  if (left != null && left < _kept) _othersResume = after(60);
}
