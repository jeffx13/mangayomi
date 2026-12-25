import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/accent_from_covers_state_provider.dart';
import 'package:mangayomi/providers/theme_provider.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/cover_color.dart';

/// Each cover's color, worked out once; null for a gray one.
final _colors = <Object, Color?>{};

/// Buttons, links and selections in the cover's color; a gray or missing cover
/// keeps the app's accent.
class CoverTheme extends ConsumerStatefulWidget {
  const CoverTheme({super.key, required this.manga, required this.child});

  final Manga manga;
  final Widget child;

  @override
  ConsumerState<CoverTheme> createState() => _CoverThemeState();
}

class _CoverThemeState extends ConsumerState<CoverTheme> {
  Object? _cover;
  Color? _color;

  /// Takes the color of [manga]'s cover, keeping the one shown until that of
  /// a changed cover is known.
  void _follow(Manga manga) {
    final custom = manga.customCoverImage;
    final url = manga.customCoverFromTracker ?? manga.imageUrl ?? '';
    if (custom == null && url.isEmpty) {
      _cover = _color = null;
      return;
    }
    // Watched on every build, as the headers of the request are.
    final image = resolveCoverImage(manga, ref);
    final cover = (manga.id, custom?.length, custom == null ? url : null);
    if (cover == _cover) return;
    _cover = cover;
    if (_colors.containsKey(cover)) {
      _color = _colors[cover];
    } else {
      // Not while building: a picture at hand answers at once.
      scheduleMicrotask(() => _read(image, cover));
    }
  }

  void _read(ImageProvider image, Object cover) {
    final stream = image.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) async {
        stream.removeListener(listener);
        try {
          final bytes = await info.image.toByteData();
          if (bytes != null) {
            _show(
              cover,
              _colors[cover] = dominantColor(bytes.buffer.asUint8List()),
            );
          }
        } finally {
          info.dispose();
        }
      },
      // Not kept: the cover may load another time.
      onError: (_, _) {
        stream.removeListener(listener);
        _show(cover, null);
      },
    );
    stream.addListener(listener);
  }

  void _show(Object cover, Color? color) {
    if (mounted && cover == _cover && color != _color) {
      setState(() => _color = color);
    }
  }

  /// [app] with its accent roles in [color], laid out for the language as
  /// [app] is, so the two can be faded into each other.
  ThemeData _accented(ThemeData app, Color color) {
    final theme = ref.watch(accentThemeProvider((app.brightness, color)));
    return ThemeData.localize(
      theme.copyWith(platform: app.platform),
      theme.typography.geometryThemeFor(
        MaterialLocalizations.of(context).scriptCategory,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(accentFromCoversStateProvider)) {
      _follow(widget.manga);
    } else {
      _cover = _color = null;
    }
    final app = Theme.of(context);
    final color = _color;
    // Fades in when the color arrives, rather than switching under the eye.
    return AnimatedTheme(
      data: color == null ? app : _accented(app, color),
      duration: ShioriMotion.stillOf(context)
          ? Duration.zero
          : ShioriMotion.standard,
      child: widget.child,
    );
  }
}
