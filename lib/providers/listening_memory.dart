import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Where the voice was in a chapter, as ReadAloud.place has it.
typedef HeardPlace = ({int chapterId, Map<String, dynamic> place});

/// What of listening outlives the app: what was heard last, for its bar to come
/// back, and where the voice's sleep timer that ran out was set. An audiobook
/// has its place in its own row, and none here.
typedef ListeningMemory = ({HeardPlace? last, HeardPlace? slept});

/// Where the next reader opened on that chapter goes, and whether it reads on
/// from there: set by the bar of a voice that ended with the app.
({HeardPlace heard, bool play})? pendingReadAloud;

final listeningMemoryProvider =
    NotifierProvider<ListeningMemoryNotifier, ListeningMemory>(
      ListeningMemoryNotifier.new,
    );

class ListeningMemoryNotifier extends Notifier<ListeningMemory> {
  late final Future<File?> _file = _read();

  /// What was set before the file was read, which then does not replace it.
  final _set = <String>{};

  @override
  ListeningMemory build() {
    unawaited(_file);
    return (last: null, slept: null);
  }

  Future<File?> _read() async {
    try {
      final support = await getApplicationSupportDirectory();
      final file = File(p.join(support.path, 'read_aloud.json'));
      if (file.existsSync()) {
        final json = jsonDecode(file.readAsStringSync()) as Map;
        state = (
          last: _set.contains('last') ? state.last : _placeIn(json['last']),
          slept: _set.contains('slept') ? state.slept : _placeIn(json['slept']),
        );
      }
      return file;
    } catch (error) {
      AppLogger.log('read aloud: $error', logLevel: LogLevel.warning);
      return null;
    }
  }

  static HeardPlace? _placeIn(Object? json) => switch (json) {
    {'chapter': final int id, 'place': final Map place} => (
      chapterId: id,
      place: place.cast<String, dynamic>(),
    ),
    _ => null,
  };

  static Map<String, dynamic>? _json(HeardPlace? at) =>
      at == null ? null : {'chapter': at.chapterId, 'place': at.place};

  void keepLast(HeardPlace? last) {
    _set.add('last');
    if (!_same(state.last, last)) _keep((last: last, slept: state.slept));
  }

  /// No bar at the next start for [chapterId]; another's stays.
  void forget(int chapterId) {
    if (ref.mounted && state.last?.chapterId == chapterId) keepLast(null);
  }

  /// The same for an audiobook, whichever it is.
  void forgetBook() {
    if (state.last?.place.isEmpty ?? false) keepLast(null);
  }

  void keepSlept(HeardPlace? slept) {
    _set.add('slept');
    if (!_same(state.slept, slept)) _keep((last: state.last, slept: slept));
  }

  static bool _same(HeardPlace? a, HeardPlace? b) =>
      a?.chapterId == b?.chapterId && mapEquals(a?.place, b?.place);

  void _keep(ListeningMemory next) {
    state = next;
    unawaited(
      _file.then((file) {
        try {
          file?.writeAsStringSync(
            jsonEncode({
              'last': _json(state.last),
              'slept': _json(state.slept),
            }),
          );
        } catch (error) {
          AppLogger.log('read aloud: $error', logLevel: LogLevel.warning);
        }
      }),
    );
  }
}
