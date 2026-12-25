import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/reader/reading_note.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

/// A reader that notes what it shows while the app is away, on a phone, where
/// the system may close the app.
class NotedReader extends ConsumerStatefulWidget {
  const NotedReader({super.key, required this.chapterId, required this.child});

  final int chapterId;
  final Widget child;

  @override
  ConsumerState<NotedReader> createState() => _NotedReaderState();
}

class _NotedReaderState extends ConsumerState<NotedReader> {
  AppLifecycleListener? _lifecycle;
  File? _file;

  @override
  void initState() {
    super.initState();
    if (!isMobile) return;
    _lifecycle = AppLifecycleListener(onInactive: _keep, onResume: _drop);
    unawaited(
      ReadingNote.file().then((file) => _file = file, onError: (Object _) {}),
    );
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  void _keep() {
    final file = _file;
    final chapter = chapterRepository.findByIdSync(widget.chapterId);
    // Incognito leaves no trace of what was read.
    if (file == null ||
        chapter == null ||
        ref.read(incognitoModeStateProvider)) {
      return;
    }
    ReadingNote.write(file, chapter);
  }

  void _drop() {
    if (_file case final file?) ReadingNote.drop(file);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
