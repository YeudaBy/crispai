import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/feedback.dart';
import '../../app/palette.dart';
import '../../app/theme.dart';
import '../../app/toasts.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import 'reaction_model.dart';
import 'social_repository.dart';

export 'reaction_model.dart';

/// The emoji chips under a recipe, a comment or a cooked post, and a button that opens the
/// picker. Tapping your own emoji takes it back; tapping another one switches to it. A
/// signed-out viewer is sent to sign in.
class ReactionsBar extends ConsumerStatefulWidget implements _Reactable {
  const ReactionsBar({super.key, required this.target, required this.id, required this.initial});

  @override
  final ReactionTarget target;
  @override
  final String id;
  @override
  final Reactions initial;

  @override
  ConsumerState<ReactionsBar> createState() => _ReactionsBarState();
}

/// What a reacting widget needs: the thing reacted to, and its starting summary.
abstract class _Reactable {
  ReactionTarget get target;
  String get id;
  Reactions get initial;
}

/// The shared state of a reacting widget: what is shown, the optimistic update and the picker.
mixin _Reacting<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  late Reactions _shown = (widget as _Reactable).initial;
  bool _busy = false;

  _Reactable get _of => widget as _Reactable;

  @override
  void didUpdateWidget(W old) {
    super.didUpdateWidget(old);
    final was = old as _Reactable;
    if (was.id != _of.id || was.initial != _of.initial) _shown = _of.initial;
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
      final saved = await ref.read(socialRepositoryProvider).react(_of.target, _of.id, next);
      if (mounted) setState(() => _shown = saved);
    } catch (_) {
      if (mounted) setState(() => _shown = before);
      toaster.error(t.errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openPicker({bool counts = false}) async {
    final picked = await showModalBottomSheet<Reaction>(
      context: context,
      showDragHandle: true,
      builder: (_) => _ReactionPicker(mine: _shown.mine, counts: counts ? _shown : null),
    );
    if (picked != null && mounted) await _choose(picked);
  }
}

class _ReactionsBarState extends ConsumerState<ReactionsBar> with _Reacting<ReactionsBar> {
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

/// The reactions folded into one round pill, for a row with no room for chips: the top emojis
/// and the total, or the add icon while nobody has reacted. Tapping opens the six choices with
/// their counts.
class ReactionsPill extends ConsumerStatefulWidget implements _Reactable {
  const ReactionsPill({super.key, required this.target, required this.id, required this.initial});

  @override
  final ReactionTarget target;
  @override
  final String id;
  @override
  final Reactions initial;

  @override
  ConsumerState<ReactionsPill> createState() => _ReactionsPillState();
}

class _ReactionsPillState extends ConsumerState<ReactionsPill> with _Reacting<ReactionsPill> {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final total = _shown.counts.fold(0, (n, c) => n + c.count);
    final top = [..._shown.counts]..sort((a, b) => b.count.compareTo(a.count));
    final mine = _shown.mine != null;
    return Semantics(
      container: true,
      button: true,
      label: total == 0 ? t.reactionsAdd : t.reactionsSummary(total),
      excludeSemantics: true,
      child: InkWell(
        onTap: _busy ? null : () => _openPicker(counts: true),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 48,
          constraints: const BoxConstraints(minWidth: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: mine ? p.accentSoft : null,
            border: Border.all(color: mine ? p.accent : p.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: total == 0
                ? [AppIcon(TablerIcon.moodPlus, size: 20, color: p.inkSoft)]
                : [
                    for (final c in top.take(3))
                      Text(c.emoji.emoji, style: const TextStyle(fontSize: 15, height: 1)),
                    const SizedBox(width: 4),
                    Text(
                      '$total',
                      style: TextStyle(
                        fontSize: 14,
                        color: p.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}

/// A chat bubble with its reactions kept outside it, so they never make it taller: the
/// add-reaction button sits beside the bubble's bottom corner, on the side away from the
/// avatar, and the chips sit on the bubble's bottom edge, at its start. [side] is the side the bubble leans
/// to; the button goes on the other one.
class BubbleReactions extends ConsumerStatefulWidget implements _Reactable {
  const BubbleReactions({
    super.key,
    required this.target,
    required this.id,
    required this.initial,
    required this.child,
    this.ownBubble = false,
  });

  @override
  final ReactionTarget target;
  @override
  final String id;
  @override
  final Reactions initial;

  /// The bubble itself.
  final Widget child;

  /// The viewer's own message, which leans to the other side, so the button goes first.
  final bool ownBubble;

  @override
  ConsumerState<BubbleReactions> createState() => _BubbleReactionsState();
}

class _BubbleReactionsState extends ConsumerState<BubbleReactions> with _Reacting<BubbleReactions> {
  /// How far the chips hang below the bubble: half a chip.
  static const _hang = 16.0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final counts = _shown.counts;
    final bubble = counts.isEmpty
        ? widget.child
        : Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: _hang),
                child: widget.child,
              ),
              PositionedDirectional(
                bottom: 0,
                // At the start, away from the time, which sits at the bubble's end.
                start: 12,
                child: Semantics(
                  container: true,
                  label: t.reactionsLabel,
                  child: Wrap(
                    spacing: 4,
                    children: [
                      for (final c in counts)
                        _Chip(
                          emoji: c.emoji,
                          count: c.count,
                          mine: _shown.mine == c.emoji,
                          solid: true,
                          onTap: () => _choose(c.emoji),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
    final button = Padding(
      padding: EdgeInsets.only(bottom: counts.isEmpty ? 0 : _hang),
      child: IconButton(
        tooltip: t.reactionsAdd,
        onPressed: _openPicker,
        style: IconButton.styleFrom(
          minimumSize: const Size(kControlHeight, kControlHeight),
          padding: EdgeInsets.zero,
        ),
        icon: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: p.surface2,
            border: Border.all(color: p.line),
          ),
          child: Center(child: AppIcon(TablerIcon.moodPlus, size: 18, color: p.inkSoft)),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: widget.ownBubble
          ? [button, Flexible(child: bubble)]
          : [Flexible(child: bubble), button],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.emoji,
    required this.count,
    required this.mine,
    required this.onTap,
    this.solid = false,
  });

  final Reaction emoji;
  final int count;
  final bool mine;
  final VoidCallback onTap;

  /// Painted over a bubble's edge, so it needs a background of its own.
  final bool solid;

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
            color: solid
                ? (mine
                      ? Color.alphaBlend(p.accent.withValues(alpha: 0.12), p.surface2)
                      : p.surface2)
                : (mine ? p.accent.withValues(alpha: 0.12) : null),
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
  const _ReactionPicker({this.mine, this.counts});
  final Reaction? mine;

  /// When given, each choice shows how many chose it.
  final Reactions? counts;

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
              Builder(
                builder: (context) {
                  final n = [
                    for (final c in counts?.counts ?? const <({Reaction emoji, int count})>[])
                      if (c.emoji == r) c.count,
                  ].fold(0, (a, b) => a + b);
                  return Semantics(
                    container: true,
                    button: true,
                    selected: mine == r,
                    label: n > 0 ? t.reactionChip(reactionName(t, r), n) : reactionName(t, r),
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
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Text(r.emoji, style: const TextStyle(fontSize: 28)),
                            if (n > 0)
                              PositionedDirectional(
                                bottom: -4,
                                end: -6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  constraints: const BoxConstraints(minWidth: 16),
                                  decoration: BoxDecoration(
                                    color: p.surface2,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$n',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 10,
                                      height: 1.6,
                                      fontWeight: FontWeight.w600,
                                      color: p.inkSoft,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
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
