import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/memory_probe.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

/// Without a byte or a second of video for this long, another server is named.
const loadingStuckAfter = Duration(seconds: 15);

/// What the ring over a video waits for, under it: the next episode's videos,
/// or the stream and how fast it comes.
class LoadingNote extends StatefulWidget {
  const LoadingNote({
    super.key,
    required this.shown,
    required this.player,
    this.fetching,
    this.onServers,
  });

  /// Whether the ring is up.
  final bool shown;
  final Player player;

  /// Set while the videos of another file are asked for.
  final ValueListenable<bool>? fetching;

  /// Opens the other servers; null where there is none.
  final VoidCallback? onServers;

  @override
  State<LoadingNote> createState() => _LoadingNoteState();
}

class _LoadingNoteState extends State<LoadingNote> {
  Timer? _tick;

  /// Bytes a second, 0 while mpv says none.
  int _speed = 0;
  int _still = 0;
  Duration? _position, _buffer;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(LoadingNote old) {
    super.didUpdateWidget(old);
    _follow();
  }

  void _follow() {
    if (!widget.shown) {
      _tick?.cancel();
      _tick = null;
      _speed = _still = 0;
      _position = _buffer = null;
    } else {
      _tick ??= Timer.periodic(const Duration(seconds: 1), (_) => _look());
    }
  }

  void _look() {
    final PlayerState(:position, :buffer) = widget.player.state;
    final moved = position != _position || buffer != _buffer || _speed > 0;
    setState(() {
      _still = moved ? 0 : _still + 1;
      _position = position;
      _buffer = buffer;
    });
    // Not waited for: a busy mpv answers late, and the seconds still count.
    unawaited(_readSpeed());
  }

  Future<void> _readSpeed() async {
    if (widget.player.platform case final NativePlayer mpv) {
      final speed = int.tryParse(await mpv.getProperty('cache-speed')) ?? 0;
      if (mounted && widget.shown) setState(() => _speed = speed);
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.shown) return const SizedBox.shrink();
    final l10n = context.l10n;
    final style = context.shiori.text.meta.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w700,
      shadows: const [Shadow(blurRadius: 4)],
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final fetching = widget.fetching?.value ?? false;
    final said = fetching
        ? l10n.player_finding_video
        : _speed > 0
        ? '${l10n.loading} · ${formatBytes(_speed)}/s'
        : l10n.loading;
    return CustomSingleChildLayout(
      delegate: const _UnderRing(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IgnorePointer(
            child: Semantics(
              liveRegion: true,
              child: Text(said, textAlign: TextAlign.center, style: style),
            ),
          ),
          if (!fetching &&
              _still >= loadingStuckAfter.inSeconds &&
              widget.onServers != null)
            TextButton.icon(
              onPressed: widget.onServers,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Symbols.dns_rounded),
              label: Text(l10n.player_other_servers, style: style),
            ),
        ],
      ),
    );
  }
}

/// Just under the ring in the middle of the video.
class _UnderRing extends SingleChildLayoutDelegate {
  const _UnderRing();

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) =>
      Offset((size.width - child.width) / 2, size.height / 2 + 36);

  @override
  bool shouldRelayout(_UnderRing old) => false;
}
