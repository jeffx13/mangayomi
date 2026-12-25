import 'package:mangayomi/repositories/settings_repository.dart';

/// The bypass proxy's URL (FlareSolverr, Byparr), e.g. `http://localhost:8191/v1`.
class CfProxyStore {
  /// The saved proxy URL, or an empty string if none.
  static String get url => settingsRepository.current.cfProxyUrl ?? '';

  /// Persists [value] as the proxy URL.
  static void setUrl(String value) {
    settingsRepository.update((s) => s.cfProxyUrl = value);
  }
}
