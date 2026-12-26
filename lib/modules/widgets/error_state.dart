import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/connectivity.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// What went wrong in plain words, Retry, and the cause behind Details; offline
/// it retries by itself once there is a connection. Where the site wants a
/// person, the way to its check leads, and what follows it loads by itself.
class ErrorState extends ConsumerStatefulWidget {
  const ErrorState({
    super.key,
    this.who,
    this.message,
    this.advice,
    this.detail,
    this.onRetry,
    this.action,
    this.compact = false,
    this.autofocusRetry,
    this.secondaryLabel,
    this.secondaryIcon,
    this.onSecondary,
    this.more,
  });

  /// The name of the service that was asked, for a title that names it.
  final String? who;

  /// What is wrong, where the page knows better than [detail] tells.
  final String? message;

  /// What one can do about it.
  final String? advice;

  /// The technical cause, as it was caught or in words: its first line is
  /// shown, or all of it in developer mode.
  final Object? detail;

  /// Omitted when there is nothing useful to run again.
  final VoidCallback? onRetry;

  /// The button that puts it right, where trying again doesn't: it leads, and
  /// the retry follows it.
  final Widget? action;

  /// Smaller, for use inside a list or a sheet.
  final bool compact;

  /// Whether the retry button takes the focus, as it does on a TV; false where
  /// the page already gives it to something else.
  final bool? autofocusRetry;

  /// A second way out beside the retry, such as opening a source in the
  /// browser to get past Cloudflare. Shown with [onSecondary].
  final String? secondaryLabel;
  final IconData? secondaryIcon;
  final VoidCallback? onSecondary;

  /// One more way on than trying again, under the others.
  final Widget? more;

  @override
  ConsumerState<ErrorState> createState() => _ErrorStateState();
}

class _ErrorStateState extends ConsumerState<ErrorState> {
  VoidCallback? _callOff;
  bool _offline = false;
  bool _details = false;

  /// What the cause says about the network, or null when it says nothing.
  SourceProblem? get _problem {
    final detail = widget.detail;
    if (detail == null || '$detail'.trim().isEmpty) return null;
    final problem = sourceProblem(detail);
    return problem == SourceProblem.extension ? null : problem;
  }

  @override
  void initState() {
    super.initState();
    if (const {
      SourceProblem.noConnection,
      SourceProblem.siteNotFound,
      SourceProblem.timedOut,
    }.contains(_problem)) {
      _callOff = retryWhenOnline(() {
        setState(() => _offline = false);
        _retry();
      }, waiting: () => setState(() => _offline = true));
    }
  }

  @override
  void dispose() {
    _callOff?.call();
    super.dispose();
  }

  void _retry() {
    ServiceAvailability.forget();
    if (checkOf(widget.detail) case final check?) siteChecks.tryAgain(check);
    widget.onRetry?.call();
  }

  (String, String?) _words(BuildContext context) {
    final l10n = context.l10n;
    if (checkOf(widget.detail) case final check?) {
      return (l10n.site_check_title(siteOf(check)), l10n.site_check_advice);
    }
    if (_offline) {
      return (
        l10n.failed_offline,
        widget.onRetry == null ? null : l10n.failed_offline_advice,
      );
    }
    if (widget.message case final message?) {
      return widget.advice == null
          ? _parted(message)
          : (message, widget.advice);
    }
    return switch (_problem) {
      null => (l10n.something_went_wrong, widget.advice),
      SourceProblem.siteDown ||
      SourceProblem.timedOut ||
      SourceProblem.noConnection ||
      SourceProblem.siteNotFound when widget.who != null => (
        l10n.failed_not_answering(widget.who!),
        widget.advice ?? l10n.failed_not_answering_advice,
      ),
      final problem => (
        problem.text(l10n),
        widget.advice ?? problem.advice(l10n),
      ),
    };
  }

  /// A headline, and what follows its colon under it: a whole explanation is
  /// no headline. A lone word before a colon names a kind of error, and stays.
  static (String, String?) _parted(String message) {
    final colon = RegExp('(: |：)').firstMatch(message);
    final head = colon == null ? '' : message.substring(0, colon.start);
    if (colon == null || !(head.contains(' ') || colon[0] == '：')) {
      return (message, null);
    }
    final rest = message.substring(colon.end).trim();
    return rest.isEmpty
        ? (message, null)
        : (head, rest[0].toUpperCase() + rest.substring(1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final c = tokens.color;
    final ErrorState(
      :action,
      :compact,
      :onRetry,
      :onSecondary,
      :secondaryLabel,
    ) = widget;
    final (title, advice) = _words(context);
    final check = checkOf(widget.detail);
    // The one button of the page takes the focus on a TV, which has no pointer.
    final autofocus = widget.autofocusRetry ?? isTv;
    final developer = ref.watch(developerModeStateProvider);
    final detail = switch (widget.detail?.toString().trim()) {
      null || '' => null,
      final text when developer => text,
      _ when check != null => null,
      final text => errorToastMessage(text),
    };
    final told = _details || developer;
    final low = isSideways(MediaQuery.sizeOf(context));
    final ways = [
      if (check != null)
        ShioriButton(
          autofocus: autofocus,
          onPressed: () => unawaited(siteChecks.open(check)),
          label: l10n.site_check_open,
        ),
      ?action,
      if (onRetry != null)
        action != null || check != null
            ? ShioriButton.quiet(onPressed: _retry, label: l10n.retry)
            : ShioriButton(
                autofocus: autofocus,
                onPressed: _retry,
                label: l10n.retry,
              ),
      // The web view, which the check opens in.
      if (check == null && onSecondary != null && secondaryLabel != null)
        ShioriButton.quiet(
          onPressed: onSecondary,
          icon: widget.secondaryIcon,
          label: secondaryLabel,
        ),
      ?widget.more,
      if (detail != null && !told)
        ShioriButton.quiet(
          onPressed: () => setState(() => _details = true),
          label: l10n.details,
        ),
    ];

    final page = Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: ShioriSpace.s24,
          vertical: compact ? ShioriSpace.s16 : ShioriSpace.s32,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: low ? 520 : 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (check == null)
                ShioriFace(
                  ShioriMood.worried,
                  width: tokens.scaled(compact ? 64 : 104),
                )
              else
                Icon(
                  Symbols.shield_person_rounded,
                  size: tokens.scaled(compact ? 40 : 64),
                  color: c.fgMuted,
                ),
              SizedBox(height: compact ? ShioriSpace.s12 : ShioriSpace.s24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: tokens.text.section.copyWith(color: c.fg),
              ),
              if (advice != null) ...[
                const SizedBox(height: ShioriSpace.s8),
                Text(
                  advice,
                  textAlign: TextAlign.center,
                  style: tokens.text.body.copyWith(color: c.fgMuted),
                ),
              ],
              SizedBox(height: compact ? ShioriSpace.s16 : ShioriSpace.s24),
              if (low)
                Wrap(
                  spacing: ShioriSpace.s8,
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: ways,
                )
              else
                ...ways,
              if (detail != null && told)
                Padding(
                  padding: const EdgeInsets.only(top: ShioriSpace.s8),
                  child: SelectableText(
                    detail,
                    textAlign: TextAlign.center,
                    style: tokens.text.meta.copyWith(color: c.fgMuted),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return AfterSiteCheck(url: check, again: _retry, says: true, child: page);
  }
}
