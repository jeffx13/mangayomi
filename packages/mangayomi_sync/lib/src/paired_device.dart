/// A device allowed to sync with a host or server.
class PairedDevice {
  const PairedDevice({
    required this.fingerprint,
    required this.name,
    required this.pairedAt,
    this.lastSyncAt,
  });

  factory PairedDevice.fromJson(Map<String, dynamic> json) => PairedDevice(
    fingerprint: json['fingerprint'] as String,
    name: json['name'] as String,
    pairedAt: json['pairedAt'] as int,
    lastSyncAt: json['lastSyncAt'] as int?,
  );

  /// SHA-256 of the device's certificate: what the host checks.
  final String fingerprint;

  /// What the device called itself when it paired; for the user only.
  final String name;
  final int pairedAt;

  /// When it last synced, where the host keeps track.
  final int? lastSyncAt;

  Map<String, dynamic> toJson() => {
    'fingerprint': fingerprint,
    'name': name,
    'pairedAt': pairedAt,
    if (lastSyncAt != null) 'lastSyncAt': lastSyncAt,
  };
}

/// Under which a host tells its own name, in its answer to a pairing and to
/// each sync request.
const syncHostNameKey = 'hostName';

/// The most bytes of a device name a host takes.
const maxDeviceNameBytes = 200;

/// [name] as a host takes it: trimmed, and cut to [maxDeviceNameBytes] of
/// UTF-8 between characters. Null when nothing is left.
String? fitDeviceName(String name) {
  final runes = name.trim().runes.toList();
  final fitted = StringBuffer();
  var bytes = 0;
  for (final rune in runes) {
    final size = rune < 0x80
        ? 1
        : (rune < 0x800 ? 2 : (rune < 0x10000 ? 3 : 4));
    if (bytes + size > maxDeviceNameBytes) break;
    bytes += size;
    fitted.writeCharCode(rune);
  }
  final result = fitted.toString().trim();
  return result.isEmpty ? null : result;
}
