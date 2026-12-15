import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import 'social_repository.dart';
import '../../app/toasts.dart';

/// Asks why [id] is being reported and sends it to the moderators. A signed-out viewer is
/// sent to sign in first, since reports are tied to an account.
Future<void> showReportSheet(
  BuildContext context,
  WidgetRef ref,
  ReportTarget target,
  String id,
) async {
  if (ref.read(sessionProvider).value == null) {
    await context.push('/login');
    return;
  }
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ReportSheet(target: target, id: id),
  );
  if (sent == true && context.mounted) {
    AppToaster.of(context).message(AppLocalizations.of(context).reportThanks);
  }
}

class ReportSheet extends ConsumerStatefulWidget {
  const ReportSheet({super.key, required this.target, required this.id});
  final ReportTarget target;
  final String id;

  @override
  ConsumerState<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<ReportSheet> {
  ReportReason? _reason;
  bool _urgent = false;
  final _details = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final reason = _reason;
    if (reason == null || _sending) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(socialRepositoryProvider)
          .report(widget.target, widget.id, reason, details: _details.text, urgent: _urgent);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() => _sending = false);
        AppToaster.of(context).error(AppLocalizations.of(context).errorGeneric);
      }
    }
  }

  String _label(AppLocalizations t, ReportReason reason) => switch (reason) {
    ReportReason.spam => t.reportSpam,
    ReportReason.abuse => t.reportAbuse,
    ReportReason.copyright => t.reportCopyright,
    ReportReason.dangerous => t.reportDangerous,
    ReportReason.nsfw => t.reportNsfw,
    ReportReason.other => t.reportOther,
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.reportTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(t.reportReason, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final reason in ReportReason.values)
                    AppChip(
                      label: _label(t, reason),
                      selected: _reason == reason,
                      onSelected: (_) => setState(() => _reason = reason),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _details,
                minLines: 2,
                maxLines: 5,
                maxLength: 2000,
                decoration: InputDecoration(labelText: t.reportDetails),
              ),
              MergeSemantics(
                child: InkWell(
                  onTap: () => setState(() => _urgent = !_urgent),
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: AppCheckBox(
                              value: _urgent,
                              onChanged: (on) => setState(() => _urgent = on),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t.reportUrgent, style: theme.textTheme.bodyLarge),
                                Text(
                                  t.reportUrgentHint,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ShadButton(
                enabled: !(_reason == null || _sending),
                onPressed: _reason == null || _sending ? null : _send,
                leading: _sending
                    ? const ButtonSpinner()
                    : AppIcon(
                        TablerIcon.flag,
                        size: 20,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                child: Text(t.reportSubmit),
              ),
              const SizedBox(height: 4),
              ShadButton.ghost(
                enabled: !_sending,
                onPressed: _sending ? null : () => Navigator.of(context).pop(false),
                child: Text(t.cancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small flag button that reports a comment or a cooked post. Hidden for the viewer's own.
class ReportIconButton extends ConsumerWidget {
  const ReportIconButton({super.key, required this.target, required this.id});
  final ReportTarget target;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return IconButton(
      tooltip: t.report,
      onPressed: () => showReportSheet(context, ref, target, id),
      icon: AppIcon(TablerIcon.flag, size: 20, semanticLabel: t.report),
    );
  }
}
