import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart'
    show ReaderChromeGate;
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

(Color, Color, Color, ShioriDensity, String?, TargetPlatform)? _for;
ThemeData? _theme;

const bookFloatingRoom = EdgeInsets.fromLTRB(
  ShioriSpace.s8,
  0,
  ShioriSpace.s8,
  ShioriSpace.s8,
);

/// The last theme made is kept, since they are built often.
ThemeData bookPageTheme(BuildContext context, BookTheme page) {
  final tokens = context.shiori;
  final app = Theme.of(context);
  final now = (
    page.bg,
    page.fg,
    page.link,
    tokens.density,
    tokens.text.body.fontFamily,
    app.platform,
  );
  if (now == _for) return _theme!;
  _for = now;
  final theme = buildShioriPageTheme(
    ground: page.bg,
    ink: page.fg,
    accent: page.link,
    density: tokens.density,
    fontFamily: tokens.text.body.fontFamily,
  );
  return _theme = theme.copyWith(
    platform: app.platform,
    textTheme: theme.textTheme.apply(
      fontFamilyFallback: app.textTheme.bodyMedium?.fontFamilyFallback,
    ),
  );
}

class BookGlass extends StatelessWidget {
  const BookGlass({
    super.key,
    required this.page,
    required this.child,
    this.radius = ShioriShape.pill,
    this.opacity = 1,
  });

  final BookTheme page;
  final Widget child;
  final double radius;

  final double opacity;

  @override
  Widget build(BuildContext context) {
    final theme = bookPageTheme(context, page);
    return Theme(
      data: theme,
      child: ShioriGlassScope(
        // Only iOS blurs a web view from above it: elsewhere the words under
        // a translucent surface would show sharp.
        clear: isIOS && ShioriGlassScope.of(context),
        child: ShioriGlass(
          radius: radius,
          opacity: opacity,
          ground: theme.extension<ShioriTokens>()!.color.ink1,
          overWebView: true,
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );
  }
}

class BookAppear extends StatelessWidget {
  const BookAppear({
    super.key,
    required this.shown,
    required this.from,
    required this.builder,
  });

  final bool shown;
  final double from;
  final Widget Function(double there) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: shown ? 1 : 0),
    duration: ShioriMotion.of(context, ShioriMotion.enter),
    curve: shown ? ShioriMotion.enterCurve : ShioriMotion.exitCurve,
    // Gone, it costs no blur and takes no touch.
    builder: (context, there, _) => there <= 0
        ? const SizedBox.shrink()
        : ReaderChromeGate(
            shown: shown,
            child: Transform.translate(
              offset: Offset(0, from * (1 - there)),
              child: builder(there.clamp(0, 1)),
            ),
          ),
  );
}
