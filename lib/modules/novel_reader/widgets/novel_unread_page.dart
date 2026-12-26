import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/browse/extension/widgets/update_extension.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The reader while the chapter's text is not there: loading, or why it
/// isn't, with a way to try again.
class NovelUnreadPage extends StatelessWidget {
  const NovelUnreadPage({
    super.key,
    required this.chapter,
    required this.error,
    required this.onRetry,
  });

  final Chapter chapter;

  /// Null while loading.
  final Object? error;
  final VoidCallback onRetry;

  /// Offered where the novel's source has an update, which may mend it.
  Widget? _updateAction() {
    final manga = chapter.manga.value;
    if (manga == null || (manga.isLocalArchive ?? false)) return null;
    return updateSourceAction(
      getSource(
        manga.lang!,
        manga.source!,
        manga.sourceId,
        installedOnly: true,
      ),
      onUpdated: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.shiori.color.ink0,
      appBar: AppBar(
        title: const Text(''),
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
      ),
      body: switch (error) {
        final error? => ErrorState(
          who: chapter.manga.value?.source,
          detail: error,
          action: _updateAction(),
          onRetry: onRetry,
        ),
        null => const ShioriLoading(),
      },
    );
  }
}
