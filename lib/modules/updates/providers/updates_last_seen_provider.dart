import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/new_chapters/new_chapters.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:mangayomi/repositories/update_repository.dart'
    show countNewUpdates;

part 'updates_last_seen_provider.g.dart';

final updatesRuleProvider = Provider.autoDispose<String>((ref) {
  String rule(Settings s) =>
      jsonEncode([s.skipDuplicateChapters, s.filterScanlatorList]);
  final now = rule(settingsRepository.current);
  final changes = settingsRepository.watch().listen((settings) {
    if (rule(settings) != now) ref.invalidateSelf();
  });
  ref.onDispose(changes.cancel);
  return now;
});

/// The kind whose tab Updates was asked to open on.
final updatesKindAsked = ValueNotifier<ItemType?>(null);

/// The badge counts only what was found since, as Mihon's does.
@riverpod
class UpdatesLastSeenState extends _$UpdatesLastSeenState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.updatesLastSeenAt ?? 0;
  }

  void markSeen() {
    final now = DateTime.now().millisecondsSinceEpoch;
    state = now;
    settingsRepository
        .update((s) => s.updatesLastSeenAt = now)
        .then((_) => syncNewChapterBadge());
  }
}

bool isUpdatesLocation(String? location) =>
    location != null && Uri.tryParse(location)?.path == '/updates';
