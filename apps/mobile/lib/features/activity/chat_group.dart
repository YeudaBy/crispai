import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../app/brand_mark.dart';
import '../../app/controls.dart';
import '../../app/feedback.dart';
import '../../app/palette.dart';
import '../../app/theme.dart' show kControlHeight;
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import 'activity_repository.dart';

/// The group picture of "What's cooking?": Crispi's logo on a warm circle. Decorative.
class GroupAvatar extends StatelessWidget {
  const GroupAvatar({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: p.accentSoft, shape: BoxShape.circle),
      child: BrandMark(size: size * 0.62, behind: p.accentSoft),
    );
  }
}

/// The chat's top bar title, like a group chat's: the group picture, its name and whose
/// messages are in view. Tapping it opens the group's details.
class GroupHeader extends StatelessWidget {
  const GroupHeader({super.key, required this.scope, required this.onTap});
  final ActivityScope scope;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    final subtitle = scope == ActivityScope.everyone
        ? t.activityGroupEveryone
        : t.activityGroupFollowing;
    return Semantics(
      button: true,
      header: true,
      excludeSemantics: true,
      label: '${t.activityGroupName}. $subtitle',
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kControlHeight),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 8, 4),
            child: Row(
              children: [
                const GroupAvatar(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.activityGroupName,
                        textDirection: TextDirection.ltr,
                        maxLines: 1,
                        style: text.titleMedium?.copyWith(
                          color: p.ink,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: p.inkMuted, height: 1.3),
                      ),
                    ],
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

/// The details of "What's cooking?", the way a chat app shows a group's details: its picture and
/// name, a few quick actions, what the chat is, how to show up in it, whose messages to see and
/// who sees you. Picking whose messages to see goes back to the chat with that choice.
class GroupInfoScreen extends ConsumerWidget {
  const GroupInfoScreen({super.key, required this.scope});
  final ActivityScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    final viewer = ref.watch(sessionProvider).value;
    final body = text.bodyMedium?.copyWith(color: p.inkSoft, height: 1.5);
    return Scaffold(
      appBar: AppBar(title: Text(t.activityGroupInfo)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const Center(child: GroupAvatar(size: 112)),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text(
              t.activityGroupName,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: text.headlineSmall?.copyWith(color: p.ink, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            t.activityGroupKind,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Action(
                icon: TablerIcon.newRecipe,
                label: t.activityActionNew,
                onTap: () => context.push('/drafts'),
              ),
              _Action(
                icon: TablerIcon.search,
                label: t.activityActionSearch,
                onTap: () => context.go('/search'),
              ),
              if (viewer != null)
                _Action(
                  icon: TablerIcon.eye,
                  label: t.activityActionVisibility,
                  onTap: () => context.push('/settings'),
                )
              else
                _Action(
                  icon: TablerIcon.user,
                  label: t.activityActionSignIn,
                  onTap: () => context.push('/login'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _Card(
            title: t.activityAboutTitle,
            children: [Text(t.activityAboutBody, style: body)],
          ),
          _Card(
            title: t.activityJoinTitle,
            children: [
              _Way(icon: TablerIcon.chefHat, text: t.activityJoinCooked),
              _Way(icon: TablerIcon.newRecipe, text: t.activityJoinPublish),
              _Way(icon: TablerIcon.comment, text: t.activityJoinComment),
            ],
          ),
          _Card(
            title: t.activityShowTitle,
            children: viewer != null
                ? [
                    _ScopeRow(
                      label: t.activityShowFollowing,
                      hint: t.activityShowFollowingHint,
                      selected: scope == ActivityScope.following,
                      onTap: () => _pick(context, ActivityScope.following),
                    ),
                    _ScopeRow(
                      label: t.activityShowEveryone,
                      hint: t.activityShowEveryoneHint,
                      selected: scope == ActivityScope.everyone,
                      onTap: () => _pick(context, ActivityScope.everyone),
                    ),
                  ]
                : [
                    Text(t.activitySignInForFollowing, style: body),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AppLink(label: t.signIn, onTap: () => context.push('/login')),
                    ),
                  ],
          ),
          if (viewer != null)
            _Card(
              title: t.activityVisibilityTitle,
              children: [
                Text(
                  t.activityVisibilityNow(switch (viewer.activityVisibility) {
                    ActivityVisibility.followers => t.visibilityFollowers,
                    ActivityVisibility.public => t.visibilityPublic,
                    ActivityVisibility.anonymous => t.visibilityAnonymous,
                  }),
                  style: body,
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppLink(
                    label: t.activityVisibilityChange,
                    onTap: () => context.push('/settings'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _pick(BuildContext context, ActivityScope picked) {
    AppFeedback.tick();
    context.pop(picked);
  }
}

/// A round quick action under the group's name.
class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});
  final TablerIcon icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: label,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 96,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.line),
                  ),
                  child: AppIcon(icon, size: 22, color: p.accent),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: p.inkSoft),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A titled section of the details.
class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: text.titleSmall?.copyWith(color: p.ink, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

/// One way to show up in the chat.
class _Way extends StatelessWidget {
  const _Way({required this.icon, required this.text});
  final TablerIcon icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: p.accentSoft, shape: BoxShape.circle),
            child: AppIcon(icon, size: 20, color: p.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: p.inkSoft, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Whose messages the chat shows: a radio row. Picking one goes back to the chat with it.
class _ScopeRow extends StatelessWidget {
  const _ScopeRow({
    required this.label,
    required this.hint,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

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
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // A radio dot: filled when picked; never colour alone, the ring changes too.
                Container(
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
                const SizedBox(width: 12),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
