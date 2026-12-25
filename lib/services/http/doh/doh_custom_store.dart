import 'package:mangayomi/repositories/settings_repository.dart';

/// The user's own DNS-over-HTTPS endpoint, kept in Settings.
class DohCustomStore {
  /// The saved custom DoH URL, or an empty string if none.
  static String get url => settingsRepository.current.customDohUrl ?? '';

  /// Persists [value] as the custom DoH URL.
  static void setUrl(String value) {
    settingsRepository.update((s) => s.customDohUrl = value);
  }
}
