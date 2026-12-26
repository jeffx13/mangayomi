import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/services/crash_report_issue.dart';
import 'package:mangayomi/utils/device_description.dart';
import 'package:mangayomi/services/external_browser.dart';

class ErrorReportsScreen extends ConsumerStatefulWidget {
  const ErrorReportsScreen({super.key});

  @override
  ConsumerState<ErrorReportsScreen> createState() => _ErrorReportsScreenState();
}

class _ErrorReportsScreenState extends ConsumerState<ErrorReportsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final reports = CrashReports.reports.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.error_reports),
        actions: [
          if (reports.isNotEmpty)
            IconButton(
              tooltip: l10n.clear,
              icon: const Icon(Symbols.delete_rounded),
              onPressed: () async {
                final confirmed = await showShioriConfirm(
                  context,
                  title: l10n.clear,
                  confirmLabel: l10n.clear,
                  destructive: true,
                );
                if (!confirmed) return;
                CrashReports.clear();
                setState(() {});
              },
            ),
        ],
      ),
      body: reports.isEmpty
          ? ShioriEmptyState(
              mood: ShioriMood.asleep,
              title: l10n.error_reports_empty,
              message: l10n.error_reports_empty_hint,
            )
          : ListView.separated(
              itemCount: reports.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) => _ReportTile(
                report: reports[index],
                onReported: () => setState(() {}),
              ),
            ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({required this.report, required this.onReported});

  final CrashReport report;

  /// Redraws the list, so the button says the fault was sent.
  final VoidCallback onReported;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final cause = report.likelyCause?.text(l10n);
    final scope = crashReportScope(report);

    return ExpansionTile(
      title: Text(report.summary, maxLines: 3, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${report.time.toLocal()}'.split('.').first +
            (report.screen == null ? '' : ' · ${report.screen}') +
            (report.occurrences > 1 ? ' · ×${report.occurrences}' : ''),
        style: context.shiori.caption,
      ),
      childrenPadding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        0,
        ShioriSpace.s16,
        ShioriSpace.s16,
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (scope == CrashReportScope.extension) ...[
          _Note(l10n.error_reports_extension_failure),
          const SizedBox(height: ShioriSpace.s12),
        ],
        if (scope == CrashReportScope.external) ...[
          _Note(l10n.error_reports_expected_failure),
          const SizedBox(height: ShioriSpace.s12),
        ],
        if (cause != null) ...[
          Text(
            l10n.error_reports_likely_cause,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: ShioriSpace.s4),
          Text(cause),
          const SizedBox(height: ShioriSpace.s12),
        ],
        if (report.stack != null)
          SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                report.stack!,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: context.shiori.text.badge.fontSize,
                ),
              ),
            ),
          ),
        const SizedBox(height: ShioriSpace.s12),
        Wrap(
          spacing: ShioriSpace.s8,
          runSpacing: ShioriSpace.s8,
          children: [
            // Only the app's own faults go to its repository, and only once.
            if (scope == CrashReportScope.app)
              ShioriButton(
                onPressed: CrashReports.wasReported(report)
                    ? null
                    : () => _report(context),
                icon: Symbols.bug_report_rounded,
                label: CrashReports.wasReported(report)
                    ? l10n.error_reports_already_reported
                    : l10n.error_reports_report,
              ),
            ShioriButton.quiet(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(
                    text: '${report.error}\n\n${report.stack ?? ''}',
                  ),
                );
                botToast(l10n.error_reports_copied, second: 2);
              },
              icon: Symbols.content_copy_rounded,
              label: l10n.error_reports_copy,
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _report(BuildContext context) async {
    final copied = context.l10n.error_reports_copied;
    final url = buildIssueUrl(
      report,
      appVersion: await appVersionDescription(),
      device: await deviceDescription(),
      logs: recentErrorsText(CrashReports.reports),
    );
    if (await ExternalBrowser.open(url.toString())) {
      CrashReports.markReported(report);
      onReported();
    } else {
      await Clipboard.setData(ClipboardData(text: url.toString()));
      botToast(copied, second: 2);
    }
  }
}

/// Says that a fault is probably not the app's, where Report is left out.
class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(ShioriSpace.s12),
    decoration: BoxDecoration(
      color: context.shiori.color.ink2,
      borderRadius: BorderRadius.circular(ShioriShape.card),
    ),
    child: Text(
      text,
      style: context.shiori.text.meta.copyWith(color: context.shiori.color.fg),
    ),
  );
}
