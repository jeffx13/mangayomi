import 'package:google_fonts/google_fonts.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'app_font_family.g.dart';

/// `raw` is the stored name, `resolved` the family Flutter uses for it.
@riverpod
class AppFontFamily extends _$AppFontFamily {
  static String? _resolveFontFamily(String? fontFamily) {
    if (fontFamily == null || fontFamily.isEmpty) return null;
    try {
      return GoogleFonts.getFont(fontFamily).fontFamily;
    } catch (error) {
      AppLogger.log(
        'Could not resolve the app font "$fontFamily": $error',
        logLevel: LogLevel.warning,
      );
      return fontFamily;
    }
  }

  @override
  (String? raw, String? resolved) build() {
    ref.watch(settingsRowProvider);
    final fontFamily = settingsRepository.current.appFontFamily;
    return (fontFamily, _resolveFontFamily(fontFamily));
  }

  void set(String? fontFamily) {
    settingsRepository.update((s) => s.appFontFamily = fontFamily);
    state = (fontFamily, _resolveFontFamily(fontFamily));
  }
}
