import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:path/path.dart' as p;

/// What became of the folder that was just added.
class OnboardingFolderStatus extends StatefulWidget {
  const OnboardingFolderStatus({
    super.key,
    required this.message,
    this.path,
    this.titles = const [],
    this.busy = false,
    this.warn = false,
  });

  final String message;

  /// Where the folder is, so the user can tell which one they picked before
  /// deciding whether to take it back.
  final String? path;

  /// What it turned out to hold. A count says the scan worked; the names say
  /// it found the right things.
  final List<String> titles;

  final bool busy;
  final bool warn;

  @override
  State<OnboardingFolderStatus> createState() => _FolderStatusState();
}

class _FolderStatusState extends State<OnboardingFolderStatus> {
  bool _expanded = false;

  /// Enough to recognise a folder by, and a stop before a first run screen
  /// turns into a library listing.
  static const _expandedLimit = 40;

  /// An iOS path starts with a long container UUID, so the end is what tells.
  static String _tail(String path) {
    final parts = p.split(path).where((part) => part != '/').toList();
    if (parts.length <= 3) return path;
    return '…/${parts.sublist(parts.length - 3).join('/')}';
  }

  Widget _titleList(TextStyle muted) {
    final collapsedCount = widget.titles.length <= 4 ? widget.titles.length : 3;
    final shown = _expanded
        ? widget.titles.take(_expandedLimit).toList()
        : widget.titles.take(collapsedCount).toList();
    final hidden = widget.titles.length - shown.length;

    return GestureDetector(
      onTap: hidden > 0 || _expanded
          ? () => setState(() => _expanded = !_expanded)
          : null,
      behavior: HitTestBehavior.opaque,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: shown.join(' · ')),
            if (hidden > 0)
              TextSpan(
                text: '  +$hidden',
                style: muted.copyWith(
                  color: context.shiori.color.fg,
                  fontWeight: FontWeight.w700,
                ),
              )
            else if (_expanded)
              TextSpan(
                text: '  ${'−'}',
                style: muted.copyWith(
                  color: context.shiori.color.fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
        textAlign: TextAlign.center,
        // Two lines when closed, so the buttons keep their place.
        maxLines: _expanded ? null : 2,
        overflow: _expanded ? TextOverflow.clip : TextOverflow.ellipsis,
        style: muted,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.warn
        ? context.shiori.color.error.foreground
        : context.shiori.color.fgMuted;
    final muted = context.shiori.caption;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.busy)
              SizedBox(
                height: 14,
                width: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: color),
              )
            else
              Icon(
                widget.warn
                    ? Symbols.info_rounded
                    : Symbols.check_circle_rounded,
                size: 18,
                color: color,
              ),
            const SizedBox(width: ShioriSpace.s8),
            Flexible(
              child: Text(
                widget.message,
                style: context.shiori.text.meta.copyWith(color: color),
              ),
            ),
          ],
        ),
        if (widget.path != null) ...[
          const SizedBox(height: ShioriSpace.s8),
          Text(
            _tail(widget.path!),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: muted.copyWith(fontSize: context.shiori.text.badge.fontSize),
          ),
        ],
        if (widget.titles.isNotEmpty) ...[
          const SizedBox(height: ShioriSpace.s4),
          _titleList(muted),
        ],
      ],
    );
  }
}
