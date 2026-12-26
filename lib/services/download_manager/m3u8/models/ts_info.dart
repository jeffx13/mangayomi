import 'dart:typed_data';

/// One piece of a stream to save: a media segment, or the init section that
/// those after it need in front of them.
class TsInfo {
  final String name;
  final String url;

  /// The part of [url] that is this piece; all of it when null.
  final ({int start, int length})? range;

  /// The media sequence number, from which an unnamed IV is made.
  final int sequence;

  /// Where the key of an encrypted piece is, and the IV the playlist names.
  final ({String url, Uint8List? iv})? encryption;

  /// The bytes found at [encryption].
  Uint8List? key;

  TsInfo(
    this.name,
    this.url, {
    this.range,
    this.sequence = 0,
    this.encryption,
    this.key,
  });

  @override
  String toString() => 'TsInfo(name: $name, url: $url)';
}
