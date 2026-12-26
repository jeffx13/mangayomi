import 'dart:async';

import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/sync/pulled_places.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// What a reader or player makes of a [PulledPlace]: what to call it, how to
/// get there, and how back where it has no way back of its own.
typedef PlaceOffer = ({
  String place,
  VoidCallback go,
  VoidCallback? back,
  String? backTo,
});

/// One quiet line at the foot, "Page 14 on your PC": it goes there on a tap,
/// and goes away once [here] changes. It never moves anything by itself.
class OtherPlaceOffer extends StatefulWidget {
  const OtherPlaceOffer({
    super.key,
    required this.mangaId,
    required this.chapterId,
    required this.here,
    required this.offer,
    this.room = const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
  });

  final int? mangaId;
  final int? chapterId;

  /// The page or second on screen.
  final Object? here;

  /// Null for a place there is nothing to offer about.
  final PlaceOffer? Function(PulledPlace place) offer;

  /// Around it, while it shows.
  final EdgeInsets room;

  @override
  State<OtherPlaceOffer> createState() => _OtherPlaceOfferState();
}

class _OtherPlaceOfferState extends State<OtherPlaceOffer> {
  PlaceOffer? _offer;
  String? _device;
  Object? _at;
  int? _chapter;

  /// Where one came from, for the moments the way back is offered.
  ({String label, VoidCallback go})? _back;
  Timer? _backEnds;

  @override
  void initState() {
    super.initState();
    pulledPlaces.addListener(_pulled);
  }

  @override
  void dispose() {
    pulledPlaces.removeListener(_pulled);
    _backEnds?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(OtherPlaceOffer old) {
    super.didUpdateWidget(old);
    if (_offer != null &&
        (widget.here != _at || widget.chapterId != _chapter)) {
      _offer = null;
    }
  }

  void _pulled() {
    final place = placeFor(
      pulledPlaces.value,
      mangaId: widget.mangaId,
      chapterId: widget.chapterId,
    );
    if (place == null || !mounted) return;
    final offer = widget.offer(place);
    if (offer == null) return;
    setState(() {
      _offer = offer;
      _device = place.device;
      _at = widget.here;
      _chapter = widget.chapterId;
      _back = null;
    });
  }

  void _go(PlaceOffer offer) {
    final back = offer.back;
    setState(() {
      _offer = null;
      if (back != null) {
        _back = (label: offer.backTo!, go: back);
        _backEnds?.cancel();
        _backEnds = Timer(const Duration(seconds: 8), () {
          if (mounted) setState(() => _back = null);
        });
      }
    });
    offer.go();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final offer = _offer;
    final back = _back;
    if (offer == null && back == null) return const SizedBox.shrink();
    final c = context.shiori.color;
    final device = _device;
    return Padding(
      padding: widget.room,
      child: Material(
        color: c.ink1,
        shape: const StadiumBorder(),
        child: Semantics(
          liveRegion: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (offer != null) ...[
                Flexible(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ShioriSpace.s16,
                    ),
                    child: Text(
                      device == null || device.isEmpty
                          ? l10n.place_on_other(offer.place)
                          : l10n.place_on_device(offer.place, device),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.shiori.text.meta.copyWith(color: c.fg),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _go(offer),
                  child: Text(l10n.place_go),
                ),
              ] else
                TextButton.icon(
                  icon: const Icon(Symbols.undo_rounded),
                  onPressed: () {
                    setState(() => _back = null);
                    back.go();
                  },
                  label: Text(l10n.place_back(back!.label)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
