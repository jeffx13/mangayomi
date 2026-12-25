import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'removed_folders.g.dart';

/// Names of local folders the user removed: their titles stay hidden until
/// a folder of that name is added again. Invalidated when the list changes.
@riverpod
Set<String> removedLocalFolders(Ref ref) =>
    (settingsRepository.currentOrNull?.removedLocalFolders ?? const []).toSet();
