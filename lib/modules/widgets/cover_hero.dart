import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

typedef _Flight = ({Object tag, int? mangaId, ImageProvider? image});

/// The cover last tapped, for the title's page it opens to take.
_Flight? _tapped;

/// The cover tapped to open [mangaId]'s page: its tag, and the picture it shows.
({Object tag, ImageProvider? image})? takeCoverFlight(int mangaId) {
  final flight = _tapped;
  if (flight == null || flight.mangaId != mangaId) return null;
  _tapped = null;
  return (tag: flight.tag, image: flight.image);
}

/// Names the title of a tapped cover that had none yet, as a source's has.
void aimCoverFlight(int mangaId) {
  if (_tapped case (:final tag, mangaId: null, :final image)) {
    _tapped = (tag: tag, mangaId: mangaId, image: image);
  }
}

/// The flight that opened the title page, for its cover.
class CoverFlightScope extends InheritedWidget {
  const CoverFlightScope({
    super.key,
    required this.flight,
    required super.child,
  });

  final ({Object tag, ImageProvider? image})? flight;

  static ({Object tag, ImageProvider? image})? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CoverFlightScope>()?.flight;

  @override
  bool updateShouldNotify(CoverFlightScope old) => flight != old.flight;
}

/// The title page's cover flies, whichever way it goes: a source's cover has
/// words and marks on it, which would stretch.
Widget coverShuttle(
  BuildContext flight,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext from,
  BuildContext to,
) => ((direction == HeroFlightDirection.push ? to : from).widget as Hero).child;

/// A cover that grows into its title's page and back. Each has a tag of its
/// own, so a title shown twice flies from the one tapped.
class CoverFlight extends StatefulWidget {
  const CoverFlight({
    super.key,
    this.mangaId,
    this.of,
    required this.image,
    this.onTv = false,
    required this.builder,
  });

  /// Null where the title has no row before it is opened.
  final int? mangaId;

  /// Tells titles apart where there is no [mangaId]: a list may give this
  /// state another one, whose cover nothing should fly back to.
  final Object? of;

  /// What the cover shows, which flies while the page's own loads.
  final ImageProvider? image;
  final bool onTv;

  /// [fly] goes around the cover's picture; [leaving] is called as it is opened.
  final Widget Function(
    BuildContext context,
    Widget Function(Widget cover) fly,
    VoidCallback leaving,
  )
  builder;

  @override
  State<CoverFlight> createState() => _CoverFlightState();
}

class _CoverFlightState extends State<CoverFlight> {
  final _own = UniqueKey();

  Object get _tag => (_own, widget.of ?? widget.mangaId);

  @override
  Widget build(BuildContext context) {
    final flies = !ShioriMotion.reducedOf(context) && (widget.onTv || !isTv);
    return widget.builder(
      context,
      (cover) => flies
          ? Hero(
              tag: _tag,
              transitionOnUserGestures: true,
              flightShuttleBuilder: coverShuttle,
              child: cover,
            )
          : cover,
      () => _tapped = (tag: _tag, mangaId: widget.mangaId, image: widget.image),
    );
  }
}
