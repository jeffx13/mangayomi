import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/cast/cast_controller.dart';
import 'package:mangayomi/modules/cast/cast_discovery.dart';
import 'package:mangayomi/modules/cast/cast_media.dart';
import 'package:mangayomi/modules/cast/cast_platform.dart';
import 'package:mangayomi/modules/cast/cast_texts.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// The one sheet of casting: the TVs found, and what the one cast to offers.
Future<void> showCastSheet(
  BuildContext context,
  CastController cast, {
  Stream<List<CastDevice>> Function() find = findCastDevices,
  bool sound = false,
}) {
  cast.watchRoutes();
  return showShioriSheet<void>(
    context,
    title: context.l10n.cast,
    builder: (_) => CastSheet(cast: cast, find: find, sound: sound),
  );
}

class CastSheet extends StatefulWidget {
  const CastSheet({
    super.key,
    required this.cast,
    required this.find,
    this.sound = false,
  });

  /// Whether what would play is a file of sound.
  final bool sound;

  final CastController cast;
  final Stream<List<CastDevice>> Function() find;

  @override
  State<CastSheet> createState() => _CastSheetState();
}

class _CastSheetState extends State<CastSheet> {
  StreamSubscription<List<CastDevice>>? _search;
  List<CastDevice> _devices = const [];
  Timer? _patience;
  bool _searched = false;
  CastSource? _source;
  bool _wasActive = false;

  @override
  void initState() {
    super.initState();
    _wasActive = widget.cast.active;
    _search = widget.find().listen(
      (devices) => setState(() => _devices = devices),
      onError: (Object _) {},
    );
    _patience = Timer(
      const Duration(seconds: 6),
      () => setState(() => _searched = true),
    );
    widget.cast.addListener(_changed);
    // What a running cast was given stays: a subtitle added by hand is not in
    // the player's list while Off.
    _source = widget.cast.source;
    if (_source == null) {
      unawaited(
        widget.cast.host.castSource().then((source) {
          if (mounted) setState(() => _source = source);
        }),
      );
    }
  }

  /// An AirPlay device picked from iOS's list starts the cast by itself,
  /// and the sheet has then done its work.
  void _changed() {
    if (!mounted) return;
    // Closed by a tap already, it lives on while it slides away.
    final open = ModalRoute.of(context)?.isCurrent ?? false;
    if (open && !_wasActive && widget.cast.active) {
      widget.cast.removeListener(_changed);
      Navigator.of(context).pop();
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.cast.removeListener(_changed);
    _patience?.cancel();
    unawaited(_search?.cancel());
    super.dispose();
  }

  Widget _note(String text) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: ShioriSpace.s16,
      vertical: ShioriSpace.s12,
    ),
    child: Text(
      text,
      style: context.shiori.text.body.copyWith(
        color: context.shiori.color.fgMuted,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cast = widget.cast;
    final source = _source;
    final noChromecast = source == null
        ? null
        : castBlocker(source, CastKind.chromecast);
    final noAirPlay = source == null
        ? null
        : castBlocker(source, CastKind.airPlay);
    // A torrent and a separate sound keep every TV out alike.
    final noTv =
        noChromecast != null &&
        noChromecast.$1 == noAirPlay?.$1 &&
        (noChromecast.$1 == CastBlocker.torrent ||
            noChromecast.$1 == CastBlocker.separateAudio);
    final subtitles = cast.subtitles;
    final others = [
      for (final device in _devices)
        if (!cast.active || device.name != cast.device) device,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cast.active) ...[
          ShioriSettingRow(
            icon: Symbols.cast_connected_rounded,
            title: castStateText(l10n, cast),
          ),
          if (cast.volume case final volume?)
            ShioriSliderRow(
              icon: Symbols.volume_up_rounded,
              title: l10n.cast_volume,
              value: volume,
              min: 0,
              max: 1,
              saveOnEnd: true,
              valueLabel: (v) => '${(v * 100).round()}%',
              onChanged: cast.setVolume,
            ),
          if (subtitles.isNotEmpty) ...[
            ShioriGroupLabel(l10n.group_subtitles),
            for (final (i, name) in [
              (null, l10n.off),
              for (final (i, (name, _)) in subtitles.indexed) (i, name),
            ])
              Semantics(
                selected: cast.track == i,
                child: ShioriSettingRow(
                  title: name,
                  trailing: cast.track == i
                      ? const Icon(Symbols.check_rounded)
                      : null,
                  onTap: () => cast.showTrack(i),
                ),
              ),
          ],
          ShioriSettingRow(
            icon: Symbols.stop_circle_rounded,
            title: l10n.cast_stop,
            onTap: () {
              Navigator.of(context).pop();
              unawaited(cast.stop());
            },
          ),
          const Divider(),
        ],
        if (noTv)
          _note(castBlockerText(l10n, noChromecast, '', sound: widget.sound))
        else ...[
          if (noChromecast != null)
            _note(
              castBlockerText(
                l10n,
                noChromecast,
                'Chromecast',
                sound: widget.sound,
              ),
            )
          else ...[
            for (final device in others)
              ShioriSettingRow(
                icon: Symbols.cast_rounded,
                title: device.name,
                subtitle: device.model,
                onTap: () {
                  Navigator.of(context).pop();
                  unawaited(cast.start(device));
                },
              ),
            if (_devices.isEmpty)
              if (_searched)
                // Refused once, iOS lets no TV be found and says nothing.
                _note(
                  isIOS
                      ? '${l10n.cast_none_found}\n${l10n.cast_local_network}'
                      : l10n.cast_none_found,
                )
              else
                Semantics(
                  liveRegion: true,
                  child: ListTile(
                    leading: const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    title: Text(l10n.cast_searching),
                  ),
                ),
          ],
          if (CastPlatform.supported)
            if (noAirPlay != null)
              _note(
                castBlockerText(
                  l10n,
                  noAirPlay,
                  l10n.cast_airplay,
                  sound: widget.sound,
                ),
              )
            else ...[
              const _AirPlayRow(),
              if (cast.route case final route?
                  when !(cast.active && cast.kind == CastKind.airPlay))
                ShioriSettingRow(
                  icon: Symbols.tv_rounded,
                  title: widget.sound
                      ? l10n.cast_play_on(route)
                      : l10n.cast_airplay_play(route),
                  onTap: () {
                    Navigator.of(context).pop();
                    unawaited(cast.startAirPlay(route));
                  },
                ),
            ],
        ],
      ],
    );
  }
}

/// A row that opens iOS's list of AirPlay devices: the system's own button,
/// drawn clear, lies over all of it.
class _AirPlayRow extends StatelessWidget {
  const _AirPlayRow();

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ExcludeSemantics(
        child: ShioriSettingRow(
          icon: Symbols.airplay_rounded,
          title: context.l10n.cast_airplay,
          subtitle: context.l10n.cast_airplay_hint,
          // The button above takes the taps; this keeps the row lit.
          onTap: () {},
        ),
      ),
      const Positioned.fill(
        child: UiKitView(
          viewType: CastPlatform.routePicker,
          hitTestBehavior: PlatformViewHitTestBehavior.opaque,
          creationParamsCodec: StandardMessageCodec(),
        ),
      ),
    ],
  );
}
