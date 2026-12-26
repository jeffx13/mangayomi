// shiori-file: the published palettes the user picks from
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The color sets listed after FlexColorScheme's own. Their places are stored,
/// so a new one goes at the end.
final appColorSets = <FlexSchemeData>[
  // From the app icon: its ring (3A5A98) and its disc (22304D).
  const FlexSchemeData(
    name: 'Tabiyomi',
    description: 'The blues of the app icon.',
    light: FlexSchemeColor(
      primary: Color(0xFF3A5A98),
      primaryContainer: Color(0xFFD8E1F6),
      secondary: Color(0xFF22304D),
      secondaryContainer: Color(0xFFDCE1EE),
      tertiary: Color(0xFF4C6EAF),
      tertiaryContainer: Color(0xFFDAE4F8),
    ),
    dark: FlexSchemeColor(
      primary: Color(0xFFA8BCEB),
      primaryContainer: Color(0xFF3A5A98),
      primaryLightRef: Color(0xFF3A5A98),
      secondary: Color(0xFFB5C1DE),
      secondaryContainer: Color(0xFF22304D),
      secondaryLightRef: Color(0xFF22304D),
      tertiary: Color(0xFF9FBAE4),
      tertiaryContainer: Color(0xFF2C4066),
      tertiaryLightRef: Color(0xFF4C6EAF),
    ),
  ),
  // Latte and Mocha: mauve, blue, teal.
  _set(
    'Catppuccin',
    light: const (Color(0xFF8839EF), Color(0xFF1E66F5), Color(0xFF179299)),
    dark: const (Color(0xFFCBA6F7), Color(0xFF89B4FA), Color(0xFF94E2D5)),
  ),
  // Frost.
  _set(
    'Nord',
    light: const (Color(0xFF5E81AC), Color(0xFF81A1C1), Color(0xFF8FBCBB)),
    dark: const (Color(0xFF88C0D0), Color(0xFF81A1C1), Color(0xFF8FBCBB)),
  ),
  // Alucard and Dracula: purple, pink, cyan.
  _set(
    'Dracula',
    light: const (Color(0xFF644AC9), Color(0xFFA3144D), Color(0xFF036A96)),
    dark: const (Color(0xFFBD93F9), Color(0xFFFF79C6), Color(0xFF8BE9FD)),
  ),
  // Faded and bright: orange, blue, aqua.
  _set(
    'Gruvbox',
    light: const (Color(0xFFAF3A03), Color(0xFF076678), Color(0xFF427B58)),
    dark: const (Color(0xFFFE8019), Color(0xFF83A598), Color(0xFF8EC07C)),
  ),
  // Dawn (iris, pine, rose) and main (iris, foam, rose).
  _set(
    'Rosé Pine',
    light: const (Color(0xFF907AA9), Color(0xFF286983), Color(0xFFD7827E)),
    dark: const (Color(0xFFC4A7E7), Color(0xFF9CCFD8), Color(0xFFEBBCBA)),
  ),
  // The themes Komikku has, by its colors; a container too light for its
  // label is deepened.
  _komikku(
    'Tachiyomi',
    light: const (
      0xFF0058CA,
      0xFFD9E2FF,
      0xFF0058CA,
      0xFFD9E2FF,
      0xFF006E1B,
      0xFF95F990,
    ),
    dark: const (
      0xFFB0C6FF,
      0xFF00429B,
      0xFFB0C6FF,
      0xFF00429B,
      0xFF7ADC77,
      0xFF005312,
    ),
  ),
  _komikku(
    'Catppuccin Mauve',
    light: const (
      0xFF8839EF,
      0xFF8839EF,
      0xFF8839EF,
      0xFFCDD0DA,
      0xFF8839EF,
      0xFFEFF1F5,
    ),
    dark: const (
      0xFFCBA6F7,
      0xFFCBA6F7,
      0xFFCBA6F7,
      0xFF313244,
      0xFFCBA6F7,
      0xFF1E1E2E,
    ),
  ),
  _komikku(
    'Green Apple',
    light: const (
      0xFF005927,
      0xFF188140,
      0xFF005927,
      0xFF97F7A9,
      0xFF9D0012,
      0xFFD33131,
    ),
    dark: const (
      0xFF7ADB8F,
      0xFF017737,
      0xFF7ADB8F,
      0xFF017737,
      0xFFFFB3AC,
      0xFFC7282A,
    ),
  ),
  _komikku(
    'Lavender',
    light: const (
      0xFF6D41C8,
      0xFF7B46AF,
      0xFF7B46AF,
      0xFFC9B0E6,
      0xFFEDE2FF,
      0xFF6D3BF0,
    ),
    dark: const (
      0xFFA177FF,
      0xFF7F5EC9,
      0xFFA177FF,
      0xFF423271,
      0xFFCDBDFF,
      0xFF5512D8,
    ),
  ),
  _komikku(
    'Midnight Dusk',
    light: const (
      0xFFBB0054,
      0xFFFFD9E1,
      0xFFBB0054,
      0xFFEFBAD4,
      0xFF006638,
      0xFF00894B,
    ),
    dark: const (
      0xFFF02475,
      0xFFBD1C5C,
      0xFFF02475,
      0xFF66183C,
      0xFF55971C,
      0xFF386412,
    ),
  ),
  _komikku(
    'Monochrome',
    light: const (
      0xFF000000,
      0xFF000000,
      0xFF000000,
      0xFF888888,
      0xFF888888,
      0xFF000000,
    ),
    dark: const (
      0xFFFFFFFF,
      0xFFFFFFFF,
      0xFFFFFFFF,
      0xFF777777,
      0xFF777777,
      0xFFFFFFFF,
    ),
  ),
  _komikku(
    'Nord Frost',
    light: const (
      0xFF5E81AC,
      0xFF54739A,
      0xFF81A1C1,
      0xFF91B4D7,
      0xFF88C0D0,
      0xFF88C0D0,
    ),
    dark: const (
      0xFF88C0D0,
      0xFF88C0D0,
      0xFF81A1C1,
      0xFF506275,
      0xFF5E81AC,
      0xFF5E81AC,
    ),
  ),
  _komikku(
    'Strawberry Daiquiri',
    light: const (
      0xFFA10833,
      0xFFCC3652,
      0xFFA10833,
      0xFFD53855,
      0xFF5F441D,
      0xFF87683D,
    ),
    dark: const (
      0xFFFFB2B8,
      0xFFCC3652,
      0xFFED4A65,
      0xFF91002A,
      0xFFE8C08E,
      0xFF775930,
    ),
  ),
  _komikku(
    'Tako',
    light: const (
      0xFF66577E,
      0xFF66577E,
      0xFF66577E,
      0xFFC8BED0,
      0xFFF3B375,
      0xFFFDD6B0,
    ),
    dark: const (
      0xFFF3B375,
      0xFFF3B375,
      0xFFF3B375,
      0xFF5C4D4B,
      0xFF66577E,
      0xFF4E4065,
    ),
  ),
  _komikku(
    'Teal & Turquoise',
    light: const (
      0xFF008080,
      0xFF007D7D,
      0xFF008080,
      0xFFCFE5E4,
      0xFFFF7F7F,
      0xFF2A1616,
    ),
    dark: const (
      0xFF40E0D0,
      0xFF40E0D0,
      0xFF40E0D0,
      0xFF18544E,
      0xFFBF1F2F,
      0xFF200508,
    ),
  ),
  _komikku(
    'Tidal Wave',
    light: const (
      0xFF006780,
      0xFFB4D4DF,
      0xFF006780,
      0xFF9AE1FF,
      0xFF92F7BC,
      0xFFC3FADA,
    ),
    dark: const (
      0xFF5ED4FC,
      0xFF004D61,
      0xFF5ED4FC,
      0xFF004D61,
      0xFF92F7BC,
      0xFFC3FADA,
    ),
  ),
  _komikku(
    'Yin & Yang',
    light: const (
      0xFF000000,
      0xFF000000,
      0xFF000000,
      0xFFDDDDDD,
      0xFFFFFFFF,
      0xFFD8E2FF,
    ),
    dark: const (
      0xFFFFFFFF,
      0xFFFFFFFF,
      0xFFFFFFFF,
      0xFF717171,
      0xFF000000,
      0xFF00419E,
    ),
  ),
  _komikku(
    'Yotsuba',
    light: const (
      0xFFAE3200,
      0xFFFFDBCF,
      0xFFAE3200,
      0xFFEBCDC2,
      0xFF6B5E2F,
      0xFFF5E2A7,
    ),
    dark: const (
      0xFFFFB59D,
      0xFF862200,
      0xFFFFB59D,
      0xFF862200,
      0xFFD7C68D,
      0xFF524619,
    ),
  ),
  _komikku(
    'Cloudflare',
    light: const (
      0xFFF38020,
      0xFFF38020,
      0xFFF38020,
      0xFFF38020,
      0xFFEFF2F5,
      0xFFEFF2F5,
    ),
    dark: const (
      0xFFF38020,
      0xFFF38020,
      0xFFF38020,
      0xFFF38020,
      0xFF1B1B22,
      0xFF1B1B22,
    ),
  ),
  _komikku(
    'Cotton Candy',
    light: const (
      0xFF8F4A4C,
      0xFFFFDAD9,
      0xFF00696D,
      0xFF9CF1F4,
      0xFF7B4E7F,
      0xFFFFD6FE,
    ),
    dark: const (
      0xFFFFB3B4,
      0xFF733336,
      0xFF80D4D8,
      0xFF004F52,
      0xFFEBB5ED,
      0xFF613766,
    ),
  ),
  _komikku(
    'Doom',
    light: const (
      0xFFFF0000,
      0xFFDE0000,
      0xFFFF0000,
      0xFFFF0000,
      0xFFBFBFBF,
      0xFFBFBFBF,
    ),
    dark: const (
      0xFFFF0000,
      0xFFDE0000,
      0xFFFF0000,
      0xFFFF0000,
      0xFFBFBFBF,
      0xFFBFBFBF,
    ),
  ),
  _komikku(
    'Matrix',
    light: const (
      0xFF00FF00,
      0xFF00FF00,
      0xFF00FF00,
      0xFF00FF00,
      0xFF000000,
      0xFF000000,
    ),
    dark: const (
      0xFF00FF00,
      0xFF00FF00,
      0xFF00FF00,
      0xFF00FF00,
      0xFFFFFFFF,
      0xFFFFFFFF,
    ),
  ),
  _komikku(
    'Mocha',
    light: const (
      0xFF89511F,
      0xFFFFDCC3,
      0xFF815511,
      0xFFFFDDB6,
      0xFF48672E,
      0xFFC9EEA7,
    ),
    dark: const (
      0xFFFFB77F,
      0xFF6C3A08,
      0xFFF6BC70,
      0xFF643F00,
      0xFFAED18D,
      0xFF314E19,
    ),
  ),
  _komikku(
    'Sapphire',
    light: const (
      0xFF1E88E5,
      0xFF1974C3,
      0xFF1E88E5,
      0xFF1E88E5,
      0xFFE1F5FE,
      0xFFE1F5FE,
    ),
    dark: const (
      0xFF1E88E5,
      0xFF1974C3,
      0xFF1E88E5,
      0xFF1E88E5,
      0xFF212121,
      0xFF212121,
    ),
  ),
];

/// A set from its primary, secondary and tertiary in each brightness.
FlexSchemeData _set(
  String name, {
  required (Color, Color, Color) light,
  required (Color, Color, Color) dark,
}) {
  FlexSchemeColor colors((Color, Color, Color) c, Brightness brightness) =>
      FlexSchemeColor.from(
        primary: c.$1,
        secondary: c.$2,
        tertiary: c.$3,
        brightness: brightness,
      );
  return FlexSchemeData(
    name: name,
    description: name,
    light: colors(light, Brightness.light),
    dark: colors(dark, Brightness.dark),
  );
}

/// A set from Komikku's six colors in each brightness: primary and its
/// container, then secondary and tertiary with theirs.
FlexSchemeData _komikku(
  String name, {
  required (int, int, int, int, int, int) light,
  required (int, int, int, int, int, int) dark,
}) {
  FlexSchemeColor colors((int, int, int, int, int, int) c) => FlexSchemeColor(
    primary: Color(c.$1),
    primaryContainer: Color(c.$2),
    secondary: Color(c.$3),
    secondaryContainer: Color(c.$4),
    tertiary: Color(c.$5),
    tertiaryContainer: Color(c.$6),
  );
  return FlexSchemeData(
    name: name,
    description: name,
    light: colors(light),
    dark: colors(dark),
  );
}

/// A color set made from one color: the color itself, moved only as far as it
/// takes to be read on each ground.
FlexSchemeData ownColorScheme(Color seed) {
  FlexSchemeColor colors(Brightness brightness) => FlexSchemeColor.from(
    primary: ShioriColors.legibleOn(seed, ShioriNeutrals.of(brightness).ground),
    brightness: brightness,
  );
  return FlexSchemeData(
    name: '',
    description: '',
    light: colors(Brightness.light),
    dark: colors(Brightness.dark),
  );
}
