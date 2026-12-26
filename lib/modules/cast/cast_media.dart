import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/cast/ts_playlist.dart';
import 'package:mangayomi/modules/cast/web_vtt.dart';
import 'package:mangayomi/services/download_manager/video_choice.dart'
    show isHlsUrl;
import 'package:mangayomi/services/http/hls_playlist.dart';
import 'package:mangayomi/services/http/hls_proxy.dart';
import 'package:mangayomi/services/subtitles/subtitle_file.dart';
import 'package:mangayomi/utils/text_decoder.dart';

enum CastKind { chromecast, airPlay }

/// The video in the player, and what mpv found in it.
class CastSource {
  const CastSource({
    required this.url,
    this.headers = const {},
    this.isLocal = false,
    this.isTorrent = false,
    this.container,
    this.videoCodec,
    this.pixelFormat,
    this.audioCodec,
    this.separateAudio = false,
    this.subtitles = const [],
    this.subtitle,
    this.title = '',
    this.episode = '',
    this.duration,
    this.sound = false,
  });

  /// Sound alone, with no picture to show.
  final bool sound;

  /// The address or, for a file of this device, the path or `file:` URI.
  final String url;
  final Map<String, String> headers;
  final bool isLocal;
  final bool isTorrent;

  /// mpv's `file-format`, `video-format`, pixel format and
  /// `audio-codec-name`; null where unknown.
  final String? container;
  final String? videoCodec;
  final String? pixelFormat;
  final String? audioCodec;

  /// The sound playing is a file of its own beside the video.
  final bool separateAudio;

  /// The source's subtitle files, as a name and an address, a path or the
  /// text itself.
  final List<(String, String)> subtitles;

  /// Which of them is shown.
  final int? subtitle;

  final String title;
  final String episode;
  final Duration? duration;
}

enum CastFormat { hls, mp4, webm, matroska, ts, dash, mp3, ogg, flac, wav }

CastFormat? castFormat(CastSource source) {
  final found = source.container?.toLowerCase() ?? '';
  final path = (Uri.tryParse(source.url)?.path ?? source.url).toLowerCase();
  if (found.contains('hls')) return CastFormat.hls;
  if (found.contains('dash')) return CastFormat.dash;
  if (found.contains('mpegts')) return CastFormat.ts;
  if (found.contains('mp4')) return CastFormat.mp4;
  if (found == 'mp3') return CastFormat.mp3;
  if (found == 'ogg') return CastFormat.ogg;
  if (found == 'flac') return CastFormat.flac;
  if (found == 'wav') return CastFormat.wav;
  if (found.contains('mkv') || found.contains('matroska')) {
    return path.endsWith('.webm') ? CastFormat.webm : CastFormat.matroska;
  }
  if (isHlsUrl(source.url)) return CastFormat.hls;
  for (final (ending, format) in const [
    ('.m3u8', CastFormat.hls),
    ('.mpd', CastFormat.dash),
    ('.mp4', CastFormat.mp4),
    ('.m4v', CastFormat.mp4),
    ('.mov', CastFormat.mp4),
    ('.webm', CastFormat.webm),
    ('.mkv', CastFormat.matroska),
    ('.ts', CastFormat.ts),
    ('.mp3', CastFormat.mp3),
    ('.ogg', CastFormat.ogg),
    ('.opus', CastFormat.ogg),
    ('.flac', CastFormat.flac),
    ('.wav', CastFormat.wav),
  ]) {
    if (path.endsWith(ending)) return format;
  }
  return null;
}

/// Why a TV cannot play a video, and what of it that is.
enum CastBlocker { torrent, separateAudio, container, videoCodec, audioCodec }

/// What is known to keep [source] off a TV of this [kind] before trying.
(CastBlocker, String)? castBlocker(CastSource source, CastKind kind) {
  final chromecast = kind == CastKind.chromecast;
  if (source.isTorrent) return (CastBlocker.torrent, '');
  if (source.separateAudio) return (CastBlocker.separateAudio, '');
  final format = castFormat(source);
  if (!chromecast &&
      (format == CastFormat.matroska ||
          format == CastFormat.webm ||
          format == CastFormat.dash)) {
    return (
      CastBlocker.container,
      format == CastFormat.matroska ? 'MKV' : format!.name.toUpperCase(),
    );
  }
  if (source.videoCodec?.toLowerCase() case final codec?) {
    final tenBit = RegExp('p1[02]|p01[02]').hasMatch(source.pixelFormat ?? '');
    if (codec == 'h264' && tenBit) {
      return (CastBlocker.videoCodec, '10-bit H.264');
    }
    if (!const {'h264', 'hevc'}.contains(codec) &&
        !(chromecast && const {'vp8', 'vp9', 'av1'}.contains(codec))) {
      return (CastBlocker.videoCodec, codec.toUpperCase());
    }
  }
  if (source.audioCodec?.toLowerCase() case final codec?) {
    if (!const {'aac', 'mp3', 'ac3', 'eac3', 'flac', 'alac'}.contains(codec) &&
        !(chromecast && const {'opus', 'vorbis'}.contains(codec))) {
      return (CastBlocker.audioCodec, codec.toUpperCase());
    }
  }
  return null;
}

const _contentTypes = {
  CastFormat.hls: 'application/vnd.apple.mpegurl',
  CastFormat.mp4: 'video/mp4',
  CastFormat.webm: 'video/webm',
  CastFormat.matroska: 'video/x-matroska',
  CastFormat.ts: 'video/mp2t',
  CastFormat.dash: 'application/dash+xml',
  CastFormat.mp3: 'audio/mpeg',
  CastFormat.ogg: 'audio/ogg',
  CastFormat.flac: 'audio/flac',
  CastFormat.wav: 'audio/wav',
};

/// The subtitles a TV of this [kind] can show with [source]: AirPlay reads
/// them only from a playlist.
List<(String, String)> castSubtitles(CastSource source, CastKind kind) {
  final format = castFormat(source);
  return kind == CastKind.chromecast ||
          format == CastFormat.hls ||
          format == CastFormat.ts && source.isLocal
      ? source.subtitles
      : const [];
}

/// What a TV loads for a video: the stream's own address where that will do,
/// else this device's proxy on [address], which lasts until [close].
class CastServing {
  CastServing(this.address, {http.Client? client})
    : _client = client ?? http.Client();

  /// This device's address on the TV's network.
  final InternetAddress address;
  final http.Client _client;
  HlsProxyService? _proxy;
  final _subtitles = <String, Future<String>>{};

  HlsProxyService get _server => _proxy ??= HlsProxyService.at(address);

  /// Whether the TV can be sent to [source]'s own address: it asks without
  /// the source's headers, and only this device reaches itself.
  bool direct(CastSource source, CastKind kind) {
    final uri = Uri.tryParse(source.url);
    final format = castFormat(source);
    return !source.isLocal &&
        // What this device plays without its ads, the TV gets the same way:
        // their places in the film would not agree.
        !HlsProxyService.instance.foundAds(source.url) &&
        source.headers.isEmpty &&
        uri != null &&
        (uri.isScheme('http') || uri.isScheme('https')) &&
        uri.host != 'localhost' &&
        !uri.host.startsWith('127.') &&
        (format == CastFormat.hls ||
            format == CastFormat.mp4 ||
            format == CastFormat.webm) &&
        // AirPlay takes subtitles only from within the playlist.
        !(kind == CastKind.airPlay &&
            format == CastFormat.hls &&
            source.subtitles.isNotEmpty);
  }

  /// [source] for a TV of this [kind], through the proxy unless [own]
  /// address is asked for.
  Future<CastLoad> load(
    CastSource source,
    CastKind kind, {
    required bool own,
  }) async {
    var format = castFormat(source) ?? CastFormat.mp4;
    final chromecast = kind == CastKind.chromecast;
    final tracks = [
      // AirPlay reads them from the playlist, below.
      if (chromecast)
        for (final (name, file) in source.subtitles)
          CastTextTrack(name: name, url: await _vtt(source, file)),
    ];
    var url = source.url;
    // AirPlay's are renditions of the playlist, picked by their place.
    var inPlaylist = false;
    if (!own) {
      final renditions =
          !chromecast && (format == CastFormat.hls || format == CastFormat.ts)
          ? await _renditions(source)
          : const <(String, String)>[];
      inPlaylist =
          renditions.isNotEmpty && castSubtitles(source, kind).isNotEmpty;
      if (source.isLocal) {
        final file = File(
          url.startsWith('file:') ? Uri.parse(url).toFilePath() : url,
        );
        if (format == CastFormat.ts) {
          // Neither kind of TV seeks in a bare transport stream: a playlist
          // over it, as the episode was before it was downloaded.
          url = await _tsPlaylist(file, source.duration ?? Duration.zero);
          format = CastFormat.hls;
          if (renditions.isNotEmpty) {
            final playlist = url;
            url = await _server.createTextUrl(
              'master.m3u8',
              ContentType('application', 'vnd.apple.mpegurl'),
              () async => addHlsSubtitles(
                '#EXTM3U\n',
                playlist,
                renditions,
                source.subtitle,
              ),
            );
          }
        } else {
          url = await _server.createFileUrl(
            file,
            ContentType.parse(_contentTypes[format]!),
          );
        }
      } else {
        url = await _server.createUrl(
          url,
          source.headers,
          contentType: format == CastFormat.hls
              ? null
              : ContentType.parse(_contentTypes[format]!),
          subtitles: format == CastFormat.hls ? renditions : const [],
          shownSubtitle: source.subtitle,
        );
      }
    }
    return CastLoad(
      url: url,
      contentType: _contentTypes[format]!,
      title: source.title,
      subtitle: source.episode,
      tracks: tracks,
      track: tracks.isEmpty && !inPlaylist ? null : source.subtitle,
      sound: source.sound,
    );
  }

  /// Tries the own address, then the proxy, then for a Chromecast that says
  /// the parts are fragmented MP4. A load that is [stale] is given up.
  Future<void> offer(
    CastTarget target,
    CastSource source,
    CastKind kind,
    Duration at, {
    required bool play,
    required bool Function() stale,
  }) async {
    if (direct(source, kind)) {
      try {
        final own = await load(source, kind, own: true);
        if (stale()) return;
        return await target.load(own, start: at, play: play);
      } on CastException catch (e) {
        if (!e.unplayable || stale()) rethrow;
      }
    }
    final proxied = await load(source, kind, own: false);
    if (stale()) return;
    try {
      await target.load(proxied, start: at, play: play);
    } on CastException catch (e) {
      if (!e.unplayable ||
          stale() ||
          kind != CastKind.chromecast ||
          castFormat(source) != CastFormat.hls) {
        rethrow;
      }
      await target.load(proxied.asFragmentedMp4(), start: at, play: play);
    }
  }

  Future<String> _tsPlaylist(File file, Duration total) async {
    final media = await _server.createFileUrl(
      file,
      ContentType('video', 'mp2t'),
    );
    final playlist = await tsFilePlaylist(file, total, media);
    if (playlist == null) {
      throw const CastException('no place to cut the file', unplayable: true);
    }
    return _server.createTextUrl(
      'playlist.m3u8',
      ContentType('application', 'vnd.apple.mpegurl'),
      () async => playlist,
    );
  }

  Future<String> _vtt(CastSource source, String file) => _server.createTextUrl(
    'subtitle.vtt',
    ContentType('text', 'vtt', charset: 'utf-8'),
    () async => toWebVtt(await _text(source, file)),
  );

  /// Each subtitle as a playlist of its one file, which is how HLS takes it.
  Future<List<(String, String)>> _renditions(CastSource source) async {
    final seconds = (source.duration?.inSeconds ?? 0) + 1;
    return [
      for (final (name, file) in source.subtitles)
        (name, await _playlistOf(await _vtt(source, file), seconds)),
    ];
  }

  Future<String> _playlistOf(String vtt, int seconds) => _server.createTextUrl(
    'subtitles.m3u8',
    ContentType('application', 'vnd.apple.mpegurl'),
    () async => [
      '#EXTM3U',
      '#EXT-X-VERSION:3',
      '#EXT-X-TARGETDURATION:$seconds',
      '#EXT-X-MEDIA-SEQUENCE:0',
      '#EXT-X-PLAYLIST-TYPE:VOD',
      '#EXTINF:$seconds.000,',
      vtt,
      '#EXT-X-ENDLIST',
      '',
    ].join('\n'),
  );

  /// A subtitle file's text, fetched once unless that fails.
  Future<String> _text(CastSource source, String file) => _subtitles[file] ??=
      fetchSubtitle(
        file,
        _client,
        video: source.url,
        headers: source.headers,
      ).then(decodeText).onError<Object>((error, stack) {
        _subtitles.remove(file);
        Error.throwWithStackTrace(error, stack);
      });

  Future<void> close() async {
    final proxy = _proxy;
    _proxy = null;
    _subtitles.clear();
    _client.close();
    await proxy?.stop();
  }
}

/// This device's address on the Wi-Fi, where an AirPlay TV reaches it.
Future<InternetAddress?> wifiAddress() async {
  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  );
  final private = RegExp(r'^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)');
  InternetAddress? other;
  for (final interface in interfaces) {
    for (final address in interface.addresses) {
      if (interface.name == 'en0') return address;
      // Not the mobile network's.
      if (!interface.name.startsWith('pdp') &&
          private.hasMatch(address.address)) {
        other ??= address;
      }
    }
  }
  return other;
}
