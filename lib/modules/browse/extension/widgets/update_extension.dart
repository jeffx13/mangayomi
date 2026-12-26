import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/extension_update.dart';
import 'package:mangayomi/services/fetch_item_sources.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:shiori/shiori.dart';

/// Any repository can list an extension under the same id, so the reader says
/// whether to trust another one's update.
Future<bool> confirmExtensionUpdate(BuildContext context, Source source) async {
  if (!hasUpdate(source) || !isForeignUpdate(source)) return true;
  return showShioriConfirm(
    context,
    title: context.l10n.update_from_other_repo,
    message: context.l10n.update_from_other_repo_msg(
      source.name ?? '',
      repoLabel(source.repo, source.updateRepo),
      source.versionLast ?? '',
      repoLabel(source.updateRepo, source.repo),
    ),
    confirmLabel: context.l10n.update,
  );
}

/// Installs [source] from the repositories, or the update they have for it.
/// A failure is told, not thrown.
Future<void> fetchExtension(WidgetRef ref, Source source) async {
  try {
    final provider = fetchItemSourcesListProvider(
      id: source.id,
      reFresh: true,
      itemType: source.itemType,
    );
    ref.invalidate(provider);
    await ref.read(provider.future);
  } catch (e, stack) {
    toastError(e, stack: stack, source: 'extension install');
  }
}

/// Installs the update [source] has, as the reader allows, and says whether it
/// is in place.
Future<bool> updateSource(
  BuildContext context,
  WidgetRef ref,
  Source source,
) async {
  if (!await confirmExtensionUpdate(context, source) || !context.mounted) {
    return false;
  }
  await fetchExtension(ref, source);
  final now = sourceRepository.getById(source.id!);
  return now != null && !hasUpdate(now);
}

/// A button that installs the newer version, which may mend a failed page; null
/// where there is none.
Widget? updateSourceAction(Source? source, {required VoidCallback onUpdated}) =>
    source == null || !hasUpdate(source)
    ? null
    : _UpdateSourceButton(source: source, onUpdated: onUpdated);

class _UpdateSourceButton extends ConsumerStatefulWidget {
  const _UpdateSourceButton({required this.source, required this.onUpdated});

  final Source source;
  final VoidCallback onUpdated;

  @override
  ConsumerState<_UpdateSourceButton> createState() =>
      _UpdateSourceButtonState();
}

class _UpdateSourceButtonState extends ConsumerState<_UpdateSourceButton> {
  var _busy = false;

  Future<void> _update() async {
    // Called even if this page rebuilt without the button meanwhile.
    final onUpdated = widget.onUpdated;
    setState(() => _busy = true);
    final done = await updateSource(context, ref, widget.source);
    if (mounted) setState(() => _busy = false);
    if (done) onUpdated();
  }

  @override
  Widget build(BuildContext context) => ShioriButton(
    label: context.l10n.update_named(widget.source.name ?? ''),
    icon: Symbols.download_rounded,
    onPressed: _busy ? null : _update,
  );
}
