import 'package:material_ui/material_ui.dart';

import '../../app/feedback.dart';
import '../../app/palette.dart';
import '../../l10n/generated/app_localizations.dart';
import '../activity/activity_repository.dart';

/// Who sees what you make, publish and comment on in "what's cooking": followers only (the
/// default), everyone, or everyone as "someone". Three rows, one picked, each with a line on
/// what it means. Saving is the caller's, so account settings and sign-up can both use it.
class ActivityVisibilityPicker extends StatelessWidget {
  const ActivityVisibilityPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final ActivityVisibility value;
  final ValueChanged<ActivityVisibility> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final options = [
      for (final v in ActivityVisibility.values)
        (
          v,
          switch (v) {
            ActivityVisibility.followers => (t.visibilityFollowers, t.visibilityFollowersHint),
            ActivityVisibility.public => (t.visibilityPublic, t.visibilityPublicHint),
            ActivityVisibility.anonymous => (t.visibilityAnonymous, t.visibilityAnonymousHint),
          },
        ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.line),
      ),
      child: Column(
        children: [
          for (final (i, (option, (label, hint))) in options.indexed) ...[
            if (i > 0) Divider(height: 1, color: p.line),
            _Row(
              label: label,
              hint: hint,
              selected: option == value,
              onTap: enabled && option != value
                  ? () {
                      AppFeedback.tick();
                      onChanged(option);
                    }
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.hint, required this.selected, this.onTap});
  final String label;
  final String hint;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      excludeSemantics: true,
      label: '$label. $hint',
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: text.bodyLarge?.copyWith(
                          color: p.ink,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(hint, style: text.bodySmall?.copyWith(color: p.inkMuted)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // A radio dot: filled when picked; never colour alone, the ring changes too.
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(top: 2),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? p.accent : p.lineStrong,
                      width: selected ? 6 : 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
