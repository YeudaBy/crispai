import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/feedback.dart';
import '../../app/palette.dart';
import '../../app/toasts.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import 'reaction_model.dart';
import 'social_repository.dart';

export 'reaction_model.dart';

/// The emoji chips under a recipe, a comment or a cooked post, and a button that opens the
/// picker. Tapping your own emoji takes it back; tapping another one switches to it. A
/// signed-out viewer is sent to sign in.
class ReactionsBar extends ConsumerStatefulWidget {
  const ReactionsBar({super.key, required this.target, required this.id, required this.initial});

  final ReactionTarget target;
  final String id;
  final Reactions initial;

  @override
  ConsumerState<ReactionsBar> createState() => _ReactionsBarState();
}

class _ReactionsBarState extends ConsumerState<ReactionsBar> {
  late Reactions _shown = widget.initial;
  bool _busy = false;

  @override
  void didUpdateWidget(ReactionsBar old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id || old.initial != widget.initial) _shown = widget.initial;
  }

  Future<void> _choose(Reaction emoji) async {
    if (ref.read(sessionProvider).value == null) {
      await context.push('/login');
      return;
    }
    if (_busy) return;
    final before = _shown;
    final next = before.mine == emoji ? null : emoji;
    final toaster = AppToaster.of(context);
    final t = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _shown = before.withMine(next);
    });
    try {
      final saved = await ref.read(socialRepositoryProvider).react(widget.target, widget.id, next);
      if (mounted) setState(() => _shown = saved);
    } catch (_) {
      if (mounted) setState(() => _shown = before);
      toaster.error(t.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openPicker() async {
    final picked = await showModalBottomSheet<Reaction>(
      context: context,
      showDragHandle: true,
      builder: (_) => _ReactionPicker(mine: _shown.mine),
    );
    if (picked != null && mounted) await _choose(picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    return Semantics(
      container: true,
      label: t.reactionsLabel,
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final c in _shown.counts)
            _Chip(
              emoji: c.emoji,
              count: c.count,
              mine: _shown.mine == c.emoji,
              onTap: () => _choose(c.emoji),
            ),
          IconButton(
            tooltip: t.reactionsAdd,
            onPressed: _openPicker,
            icon: AppIcon(TablerIcon.moodPlus, size: 20, color: p.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.emoji, required this.count, required this.mine, required this.onTap});

  final Reaction emoji;
  final int count;
  final bool mine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    return Semantics(
      container: true,
      button: true,
      selected: mine,
      label: t.reactionChip(reactionName(t, emoji), count),
      excludeSemantics: true,
      child: TapTarget(
        onTap: () {
          AppFeedback.tick();
          onTap();
        },
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: mine ? p.accent.withValues(alpha: 0.12) : null,
            border: Border.all(color: mine ? p.accent : p.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji.emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 4),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: mine ? FontWeight.w600 : FontWeight.w400,
                  color: mine ? p.accent : p.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The six emoji in a row of large targets. Returns the one tapped.
class _ReactionPicker extends StatelessWidget {
  const _ReactionPicker({this.mine});
  final Reaction? mine;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in Reaction.values)
              Semantics(
                container: true,
                button: true,
                selected: mine == r,
                label: reactionName(t, r),
                excludeSemantics: true,
                child: InkResponse(
                  onTap: () => Navigator.of(context).pop(r),
                  radius: 30,
                  child: Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: mine == r ? p.accent.withValues(alpha: 0.12) : null,
                    ),
                    child: Text(r.emoji, style: const TextStyle(fontSize: 28)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String reactionName(AppLocalizations t, Reaction r) => switch (r) {
  Reaction.heart => t.reactionHeart,
  Reaction.yum => t.reactionYum,
  Reaction.fire => t.reactionFire,
  Reaction.clap => t.reactionClap,
  Reaction.laugh => t.reactionLaugh,
  Reaction.wow => t.reactionWow,
};
