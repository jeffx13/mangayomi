library;

/// Tints are an alpha over the foreground or accent, never a color of their
/// own. The ladder is closed.
abstract final class Alphas {
  /// Chip and neutral badge fill, over the foreground.
  static const double tint = 0.08;

  /// Thin rules and connectors, over the foreground.
  static const double hairline = 0.16;

  /// Pointer and d-pad focus wash on an InkWell, over the accent.
  static const double focus = 0.14;

  /// Accent tinted badge fill, over the accent.
  static const double accentTint = 0.16;

  /// Secondary text, over the foreground.
  static const double secondary = 0.70;

  /// Ambient focusColor on a television only, over the accent. Higher than
  /// [focus] because it is read from across a room.
  static const double tvFocus = 0.45;

  /// Material's value: 0.5 misses the contrast floor on some palettes.
  static const double disabled = 0.38;

  /// A reader's chrome over the page: opaque enough to read on any page,
  /// sheer enough that the page stays present behind it.
  static const double chrome = 0.92;
}

/// Sources ship covers at about 2:3, so the box is fixed and the picture
/// cropped.
const double coverAspect = 2 / 3;
