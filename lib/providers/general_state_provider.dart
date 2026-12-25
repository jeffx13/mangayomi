import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'general_state_provider.g.dart';

@riverpod
class EnableDiscordRpcState extends _$EnableDiscordRpcState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.enableDiscordRpc ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.enableDiscordRpc = value);
  }
}

@riverpod
class HideDiscordRpcInIncognitoState extends _$HideDiscordRpcInIncognitoState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.hideDiscordRpcInIncognito ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.hideDiscordRpcInIncognito = value);
  }
}

@riverpod
class RpcShowReadingWatchingProgressState
    extends _$RpcShowReadingWatchingProgressState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.rpcShowReadingWatchingProgress ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.rpcShowReadingWatchingProgress = value);
  }
}

@riverpod
class RpcShowTitleState extends _$RpcShowTitleState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.rpcShowTitle ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.rpcShowTitle = value);
  }
}

@riverpod
class RpcShowCoverImageState extends _$RpcShowCoverImageState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.rpcShowCoverImage ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.rpcShowCoverImage = value);
  }
}

@riverpod
class UserAgentState extends _$UserAgentState {
  @override
  String build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.userAgent!;
  }

  void set(String value) {
    state = value;
    settingsRepository.update((s) => s.userAgent = value);
  }
}

@riverpod
class AutoLibraryUpdateIntervalState extends _$AutoLibraryUpdateIntervalState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.autoLibraryUpdateInterval ?? 0;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.autoLibraryUpdateInterval = value);
  }
}

@riverpod
class AutoLibraryUpdateWifiOnlyState extends _$AutoLibraryUpdateWifiOnlyState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.autoLibraryUpdateWifiOnly ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.autoLibraryUpdateWifiOnly = value);
  }
}

@riverpod
class LibraryUpdateSkipEndedState extends _$LibraryUpdateSkipEndedState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.libraryUpdateSkipEnded ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.libraryUpdateSkipEnded = value);
  }
}

@riverpod
class LibraryUpdateSkipUnreadState extends _$LibraryUpdateSkipUnreadState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.libraryUpdateSkipUnread ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.libraryUpdateSkipUnread = value);
  }
}

@riverpod
class LibraryUpdateSkipNotStartedState
    extends _$LibraryUpdateSkipNotStartedState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.libraryUpdateSkipNotStarted ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.libraryUpdateSkipNotStarted = value);
  }
}
