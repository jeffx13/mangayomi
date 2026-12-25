import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'date_format_state_provider.g.dart';

/// Settings is one large row: watched here once, not read by every field.
@Riverpod(keepAlive: true)
Stream<Settings> settingsStream(Ref ref) {
  return settingsRepository.watch();
}

@Riverpod(keepAlive: true)
class DateFormatState extends _$DateFormatState {
  @override
  String build() {
    ref.watch(settingsRowProvider);
    return ref.watch(settingsStreamProvider).value?.dateFormat ??
        settingsRepository.current.dateFormat!;
  }

  void set(String dateFormat) {
    state = dateFormat;
    settingsRepository.update((s) => s.dateFormat = dateFormat);
  }
}

@Riverpod(keepAlive: true)
class RelativeTimesTampsState extends _$RelativeTimesTampsState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return ref.watch(settingsStreamProvider).value?.relativeTimesTamps ??
        settingsRepository.current.relativeTimesTamps!;
  }

  void set(int type) {
    state = type;
    settingsRepository.update((s) => s.relativeTimesTamps = type);
  }
}
