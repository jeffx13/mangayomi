// shiori-file: the published palettes the user picks from
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/foundation.dart';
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

/// The notices of the palettes above, for the license page.
Stream<LicenseEntry> colorSetLicenses() => Stream.fromIterable([
  for (final (name, holder) in const [
    ('Catppuccin', 'Catppuccin'),
    ('Nord', 'Sven Greb'),
    ('Dracula', 'Dracula Theme'),
    ('Gruvbox', 'Pavel Pertsev'),
    ('Rosé Pine', 'Rosé Pine'),
  ])
    LicenseEntryWithLineBreaks([
      '$name color palette',
    ], 'MIT License\n\nCopyright (c) $holder\n\n$_mit'),
]);

const _mit =
    'Permission is hereby granted, free of charge, to any person obtaining a '
    'copy of this software and associated documentation files (the '
    '"Software"), to deal in the Software without restriction, including '
    'without limitation the rights to use, copy, modify, merge, publish, '
    'distribute, sublicense, and/or sell copies of the Software, and to permit '
    'persons to whom the Software is furnished to do so, subject to the '
    'following conditions:\n\n'
    'The above copyright notice and this permission notice shall be included '
    'in all copies or substantial portions of the Software.\n\n'
    'THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS '
    'OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF '
    'MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. '
    'IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY '
    'CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, '
    'TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE '
    'SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.';
