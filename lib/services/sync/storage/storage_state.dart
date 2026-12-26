// What this device remembers of a storage, in the store its engine keeps.
part of 'storage_sync.dart';

const _stateRow = 'storage';
const _queued = 'storage:queued';

class _Device {
  _Device({this.name = '', this.high = 0, Set<int>? broken})
    : broken = broken ?? {};

  factory _Device.fromJson(Map<String, dynamic> json) => _Device(
    name: json['name'] as String,
    high: json['high'] as int,
    broken: {...(json['broken'] as List).cast<int>()},
  );

  String name;

  /// The number of the newest of its files looked at.
  int high;

  /// Those of them still to be read, as they could not be.
  final Set<int> broken;

  Map<String, dynamic> toJson() => {
    'name': name,
    'high': high,
    'broken': [...broken],
  };
}

class _State {
  _State();

  factory _State.from(String? data) {
    final state = _State();
    if (data == null) return state;
    final json = jsonDecode(data) as Map<String, dynamic>;
    state
      ..next = json['next'] as int
      ..uploaded = json['uploaded'] as int
      ..packSize = json['packSize'] as int
      ..floor = json['floor'] as int;
    for (final MapEntry(:key, :value) in (json['devices'] as Map).entries) {
      state.devices[key as String] = _Device.fromJson(
        value as Map<String, dynamic>,
      );
    }
    for (final entry in json['log'] as List) {
      final [String device, int number, int stamp] = entry as List;
      state.log.add((device, number, stamp));
    }
    state.reported.addAll((json['reported'] as List).cast<String>());
    return state;
  }

  /// The number of this device's next file.
  var next = 1;

  /// The number of its newest file in the storage.
  var uploaded = 0;
  var packSize = 0;

  final devices = <String, _Device>{};

  /// Files taken in or written, in the order the engine took them, each with
  /// the engine's time after it.
  final log = <(String, int, int)>[];

  /// The engine's time of the newest entry dropped from [log].
  var floor = 0;

  /// Damaged files already told of.
  final reported = <String>{};

  static const _logLength = 300;

  _Device device(String id) => devices[id] ??= _Device();

  int high(String id) => devices[id]?.high ?? 0;

  void note(String device, int number, int stamp) {
    log.add((device, number, stamp));
    if (log.length > _logLength) floor = log.removeAt(0).$3;
  }

  /// The engine's time until which the writer of a file knew all it holds,
  /// going by the files it had [seen]: a row deleted by then, and sent again,
  /// is back for good.
  int seenBy(String writer, Map<String, int> seen) {
    var until = floor;
    for (final (device, number, stamp) in log) {
      if (device != writer && (seen[device] ?? 0) < number) break;
      until = stamp;
    }
    return until;
  }

  /// The files still to read of each device, oldest first. A file holding all
  /// its device knew stands for those before it.
  Map<String, List<_File>> pending(List<_File> files) {
    final byDevice = <String, List<_File>>{};
    for (final file in files) {
      if (!file.partial) (byDevice[file.device] ??= []).add(file);
    }
    return {
      for (final MapEntry(key: id, value: all) in byDevice.entries)
        id: _pendingOf(id, all..sort((a, b) => a.number - b.number)),
    };
  }

  List<_File> _pendingOf(String id, List<_File> all) {
    final known = device(id);
    // Numbers that went back: it was set up anew with none of its files left.
    if (all.isNotEmpty && all.last.number < known.high) known.high = 0;
    known.broken.removeWhere((n) => !all.any((file) => file.number == n));
    final last = all.where((file) => file.all).lastOrNull;
    final pack = last?.number;
    // Read all it replaces: it holds nothing this device lacks.
    if (pack != null &&
        last!.routine &&
        pack > known.high &&
        known.high > 0 &&
        known.high >= pack - 1 &&
        known.broken.isEmpty) {
      known.high = pack;
    }
    return [
      for (final file in all)
        if ((pack == null || file.number >= pack) &&
            (file.number > known.high || known.broken.contains(file.number)))
          file,
    ];
  }

  Map<String, dynamic> toJson() => {
    'next': next,
    'uploaded': uploaded,
    'packSize': packSize,
    'floor': floor,
    'devices': {
      for (final MapEntry(:key, :value) in devices.entries) key: value.toJson(),
    },
    'log': [
      for (final (device, number, stamp) in log) [device, number, stamp],
    ],
    'reported': [...reported],
  };
}
