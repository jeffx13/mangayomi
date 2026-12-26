import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/player/utils/player_labels.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

/// The facts of the stream in one line over the picture's upper edge: size,
/// codec, frames, how fast it loads, how much is ahead, what was dropped and
/// the server.
class StreamStatsLine extends StatefulWidget {
  const StreamStatsLine({
    super.key,
    required this.player,
    required this.video,
    required this.fit,
    required this.controlsShown,
  });

  final Player player;
  final ValueListenable<VideoPrefs?> video;
  final ValueListenable<BoxFit> fit;
  final ValueListenable<bool> controlsShown;

  @override
  State<StreamStatsLine> createState() => _StreamStatsLineState();
}

class _StreamStatsLineState extends State<StreamStatsLine> {
  Timer? _tick;

  /// mpv's answers, by property.
  var _said = const <String, String>{};

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(
      const Duration(seconds: 1),
      (_) => unawaited(_read()),
    );
    unawaited(_read());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _read() async {
    if (widget.player.platform case final NativePlayer mpv) {
      final said = <String, String>{};
      for (final name in const [
        'video-format',
        'container-fps',
        'cache-speed',
        'demuxer-cache-duration',
        'frame-drop-count',
        'decoder-frame-drop-count',
      ]) {
        try {
          said[name] = await mpv.getProperty(name);
        } catch (_) {
          // It closed meanwhile.
        }
        if (!mounted) return;
      }
      setState(() => _said = said);
    } else if (mounted) {
      setState(() {});
    }
  }

  List<String> _facts(BuildContext context) {
    final l10n = context.l10n;
    final PlayerState(:width, :height) = widget.player.state;
    double number(String name) => double.tryParse(_said[name] ?? '') ?? 0;
    final codec = _said['video-format'] ?? '';
    final fps = number('container-fps');
    final speed = number('cache-speed');
    final ahead = number('demuxer-cache-duration');
    final dropped =
        number('frame-drop-count') + number('decoder-frame-drop-count');
    final server = widget.video.value?.videoTrack?.title ?? '';
    return [
      if (width != null && height != null) '$width×$height',
      if (codec.isNotEmpty) codec.toUpperCase(),
      if (fps > 0)
        '${fps == fps.roundToDouble() ? fps.round() : fps.toStringAsFixed(2)} fps',
      if (speed > 0)
        speed >= 1 << 20
            ? '${(speed / (1 << 20)).toStringAsFixed(1)} MB/s'
            : '${(speed / 1024).round()} KB/s',
      l10n.stats_ahead(ahead.round()),
      l10n.stats_dropped(dropped.round()),
      if (server.isNotEmpty) server,
    ];
  }

  /// [facts] in one line, or in two of about one length where [room] is less.
  static String _broken(
    List<String> facts,
    double Function(String line) widthOf,
    double room,
  ) {
    final whole = facts.join(' · ');
    if (widthOf(whole) <= room) return whole;
    final broken = [
      for (var i = 1; i < facts.length; i++)
        (facts.take(i).join(' · '), facts.skip(i).join(' · ')),
    ];
    double longest((String, String) lines) =>
        max(widthOf(lines.$1), widthOf(lines.$2));
    final (first, second) = broken.reduce(
      (a, b) => longest(b) < longest(a) ? b : a,
    );
    return '$first\n$second';
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ListenableBuilder(
      listenable: Listenable.merge([
        widget.video,
        widget.fit,
        widget.controlsShown,
      ]),
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final PlayerState(:width, :height) = widget.player.state;
          final screen = box.biggest;
          final picture = shownSize(
            widget.fit.value,
            Size((width ?? 16).toDouble(), (height ?? 9).toDouble()),
            screen,
          ).height;
          // Under the title bar while the buttons show.
          final top = max(
            (screen.height - picture) / 2,
            MediaQuery.paddingOf(context).top +
                (widget.controlsShown.value ? kToolbarHeight : 0),
          );
          final style = context.shiori.caption.copyWith(
            color: Colors.white,
            shadows: const [Shadow(blurRadius: 4)],
            fontFeatures: const [FontFeature.tabularFigures()],
          );
          final painter = TextPainter(
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          );
          double widthOf(String line) {
            painter.text = TextSpan(
              text: line,
              style: DefaultTextStyle.of(context).style.merge(style),
            );
            return (painter..layout()).width;
          }

          final facts = _broken(
            _facts(context),
            widthOf,
            screen.width - ShioriSpace.s8 * 2,
          );
          painter.dispose();
          return Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                ShioriSpace.s8,
                top + ShioriSpace.s4,
                ShioriSpace.s8,
                0,
              ),
              child: Text(
                facts,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          );
        },
      ),
    ),
  );
}
