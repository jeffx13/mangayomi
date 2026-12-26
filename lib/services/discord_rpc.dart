import 'package:flutter_discord_rpc_fork/flutter_discord_rpc.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/general_state_provider.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/app_identity.dart';

DiscordRPC? discordRpc;

class DiscordRPC {
  final String applicationId;

  static const _retryDelay = Duration(seconds: 10);

  /// Start timestamp in millis
  final int startAt = DateTime.timestamp().millisecondsSinceEpoch;

  /// The plugin is retrying: each failed connect starts a loop that nothing
  /// stops, so one is enough.
  bool _retrying = false;

  int _nextReaderSession = 0;
  int? _activeReaderSession;

  final RpcActivity activity = RpcActivity(
    assets: const RPCAssets(largeImage: "app-icon", largeText: appName),
    buttons: [
      const RPCButton(
        label: "Get $appName",
        url: "https://github.com/$appRepository",
      ),
    ],
    details: "Idle",
    state: "-----",
    timestamps: RPCTimestamps(
      start: DateTime.timestamp().millisecondsSinceEpoch,
    ),
    activityType: ActivityType.watching,
  );

  DiscordRPC({required this.applicationId});

  Future<void> initialize() async {
    await FlutterDiscordRPC.initialize(applicationId);
  }

  Future<void> connect([dynamic ref]) async {
    final enableDiscordRpc = ref != null
        ? ref.read(enableDiscordRpcStateProvider) as bool
        : (settingsRepository.current.enableDiscordRpc ?? true);
    final incognitoMode = ref != null
        ? ref.read(incognitoModeStateProvider) as bool
        : (settingsRepository.current.incognitoMode ?? false);
    final hideDiscordRpcInIncognito = ref != null
        ? ref.read(hideDiscordRpcInIncognitoStateProvider) as bool
        : (settingsRepository.current.hideDiscordRpcInIncognito ?? true);
    if (enableDiscordRpc && (!hideDiscordRpcInIncognito || !incognitoMode)) {
      final rpc = FlutterDiscordRPC.instance;
      if (rpc.isConnected) {
        _retrying = false;
        return;
      }
      if (_retrying) return;
      try {
        await rpc.connect(autoRetry: true, retryDelay: _retryDelay);
      } catch (error, stack) {
        recordError(error, stack: stack, source: 'discord_rpc');
        return;
      }
      if (!rpc.isConnected) {
        // Discord is closed: the plugin keeps trying on its own.
        _retrying = true;
        return;
      }
      if (_activeReaderSession == null) await showIdleText();
    }
  }

  Future<void> showIdleText() async {
    await updateActivity(
      details: "Idle",
      state: "-----",
      assets: const RPCAssets(largeImage: "app-icon", largeText: appName),
    );
  }

  /// Marks a reader as the current owner of chapter presence updates.
  int beginReaderSession() {
    final session = ++_nextReaderSession;
    _activeReaderSession = session;
    return session;
  }

  /// Returns to idle only if no newer reader has replaced this one.
  Future<void> endReaderSession(int session) async {
    if (_activeReaderSession != session) return;
    _activeReaderSession = null;
    await showIdleText();
  }

  Future<void> showChapterDetails(dynamic ref, Chapter chapter) async {
    final status = chapter.manga.value!.itemType == ItemType.anime
        ? "Watching"
        : "Reading";
    final title = chapter.manga.value!.name;
    final chapterTitle = localizedMessage(
      (l10n) => nameOfChapter(chapter, chapter.manga.value, l10n),
    );
    final imageUrl = chapter.manga.value!.imageUrl;
    final rpcShowTitle = ref != null
        ? ref.read(rpcShowTitleStateProvider) as bool
        : (settingsRepository.current.rpcShowTitle ?? true);
    final rpcShowProgress = ref != null
        ? ref.read(rpcShowReadingWatchingProgressStateProvider) as bool
        : (settingsRepository.current.rpcShowReadingWatchingProgress ?? true);
    final rpcShowCoverImage = ref != null
        ? ref.read(rpcShowCoverImageStateProvider) as bool
        : (settingsRepository.current.rpcShowCoverImage ?? true);
    await updateActivity(
      details: rpcShowTitle ? "$status $title" : "Idle",
      state: rpcShowTitle && rpcShowProgress ? chapterTitle : "-----",
      assets:
          rpcShowCoverImage && imageUrl != null && imageUrl.startsWith("http")
          ? RPCAssets(
              largeImage: imageUrl,
              largeText: rpcShowTitle ? chapter.manga.value!.name : "-----",
              smallImage: "app-icon",
              smallText: appName,
            )
          : const RPCAssets(largeImage: "app-icon", largeText: appName),
    );
  }

  Future<void> showOriginalTimestamp() async {
    await updateActivity(timestamps: RPCTimestamps(start: startAt));
  }

  Future<void> updateChapterTimestamp(
    Duration position,
    Duration duration,
  ) async {
    if (!(settingsRepository.current.rpcShowReadingWatchingProgress ?? true)) {
      return;
    }
    await updateActivity(
      timestamps: RPCTimestamps(
        start: DateTime.timestamp().subtract(position).millisecondsSinceEpoch,
        end: DateTime.timestamp()
            .subtract(position)
            .add(duration)
            .millisecondsSinceEpoch,
      ),
    );
  }

  Future<void> updateActivity({
    String? state,
    String? details,
    RPCTimestamps? timestamps,
    RPCParty? party,
    RPCAssets? assets,
    RPCSecrets? secrets,
    List<RPCButton>? buttons,
    ActivityType? activityType,
  }) async {
    if (!FlutterDiscordRPC.instance.isConnected) {
      return;
    }
    if (state != null) {
      activity.state = state;
    }
    if (details != null) {
      activity.details = details;
    }
    if (timestamps != null) {
      activity.timestamps = timestamps;
    }
    if (party != null) {
      activity.party = party;
    }
    if (assets != null) {
      activity.assets = assets;
    }
    if (secrets != null) {
      activity.secrets = secrets;
    }
    if (buttons != null) {
      activity.buttons = buttons;
    }
    if (activityType != null) {
      activity.activityType = activityType;
    }
    await FlutterDiscordRPC.instance.setActivity(
      activity: activity.toRPCActivity(),
    );
  }

  Future<void> disconnect() async {
    final rpc = FlutterDiscordRPC.instance;
    // Also while retrying: disconnecting is what stops the plugin's loop.
    if (!rpc.isConnected && !_retrying) return;
    _retrying = false;
    try {
      await rpc.disconnect();
    } catch (error, stack) {
      // Never connected: nothing to close. The retries stop all the same.
      recordError(
        error,
        stack: stack,
        source: 'discord_rpc',
        level: LogLevel.info,
      );
    }
  }

  Future<void> destroy() async {
    await disconnect();
    await FlutterDiscordRPC.instance.dispose();
  }
}

class RpcActivity {
  String? state;
  String? details;
  RPCTimestamps? timestamps;
  RPCParty? party;
  RPCAssets? assets;
  RPCSecrets? secrets;
  List<RPCButton>? buttons;
  ActivityType? activityType;

  RpcActivity({
    this.state,
    this.details,
    this.timestamps,
    this.party,
    this.assets,
    this.secrets,
    this.buttons,
    this.activityType,
  });

  RPCActivity toRPCActivity() {
    return RPCActivity(
      state: state,
      details: details,
      timestamps: timestamps,
      party: party,
      assets: assets,
      secrets: secrets,
      buttons: buttons,
      activityType: activityType,
    );
  }
}
