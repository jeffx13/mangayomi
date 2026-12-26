import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// [child] in a scrolling page under the app's theme, dark.
Widget host(Widget child, {ShioriDensity density = ShioriDensity.phone}) =>
    MaterialApp(
      theme: testTheme(density: density),
      home: Scaffold(body: ListView(children: [child])),
    );

/// The theme the component tests run under.
ThemeData testTheme({ShioriDensity density = ShioriDensity.phone}) =>
    buildShioriTheme(
      brightness: Brightness.dark,
      colors: FlexColor.schemesList[2].dark,
      tintSurfaces: false,
      blendLevel: 10,
      density: density,
    );

/// [child] as a whole page, with the platform's wishes about motion.
Widget pageHost(
  Widget child, {
  ShioriDensity density = ShioriDensity.phone,
  bool disableAnimations = false,
  bool reduceMotion = false,
}) => MaterialApp(
  theme: testTheme(density: density),
  home: MediaQuery(
    data: MediaQueryData(
      disableAnimations: disableAnimations,
      reduceMotion: reduceMotion,
    ),
    child: Scaffold(body: child),
  ),
);
