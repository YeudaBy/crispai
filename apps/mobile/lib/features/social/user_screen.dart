import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../recipes/recipe_grid.dart';
import '../recipes/recipe_repository.dart';
import 'comments_screen.dart' show textDirectionOf;
import 'social_repository.dart';

final _profileProvider = FutureProvider.autoDispose.family<Profile, String>(
  (ref, handle) => ref.watch(socialRepositoryProvider).profile(handle),
);

/// Someone's public profile: who they are, a follow button and their recipes.
class UserScreen extends ConsumerWidget {
  const UserScreen({super.key, required this.handle});
  final String handle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(_profileProvider(handle));
    final profile = async.value;
    if (profile == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: async.hasError
              ? TextButton(
                  onPressed: () => ref.invalidate(_profileProvider(handle)),
                  child: Text(t.retry),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    final viewer = ref.watch(sessionProvider).value;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(profile.author.displayName)),
      body: PagedRecipeGrid(
        load: (cursor) => ref.read(recipeRepositoryProvider).byAuthor(handle, cursor: cursor),
        empty: t.emptyRecipes,
        header: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('@${profile.author.handle}', textDirection: TextDirection.ltr),
              if (profile.verifiedCreator)
                Text(t.verifiedCreator, style: TextStyle(color: theme.colorScheme.primary)),
              if (profile.bio != null && profile.bio!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(profile.bio!, textDirection: textDirectionOf(profile.bio!)),
              ],
              const SizedBox(height: 8),
              Text(
                [
                  t.recipesCount(profile.recipeCount),
                  t.followersCount(profile.followerCount),
                  t.followingCount(profile.followingCount),
                ].join(' · '),
              ),
              const SizedBox(height: 12),
              if (viewer == null)
                OutlinedButton(onPressed: () => context.push('/login'), child: Text(t.follow))
              else if (viewer.id != profile.author.id)
                FollowButton(
                  userId: profile.author.id,
                  onChanged: () => ref.invalidate(_profileProvider(handle)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class FollowButton extends ConsumerStatefulWidget {
  const FollowButton({super.key, required this.userId, this.onChanged});
  final String userId;
  final VoidCallback? onChanged;

  @override
  ConsumerState<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends ConsumerState<FollowButton> {
  bool? _following;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ref.read(socialRepositoryProvider).following(widget.userId).then((value) {
      if (mounted) setState(() => _following = value);
    }, onError: (_) {});
  }

  Future<void> _toggle() async {
    final want = !(_following ?? false);
    setState(() {
      _busy = true;
      _following = want;
    });
    try {
      final now = await ref.read(socialRepositoryProvider).setFollowing(widget.userId, want);
      if (mounted) setState(() => _following = now);
      widget.onChanged?.call();
    } catch (_) {
      if (mounted) {
        setState(() => _following = !want);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final following = _following;
    if (following == true) {
      return OutlinedButton(onPressed: _busy ? null : _toggle, child: Text(t.followingState));
    }
    return FilledButton(
      onPressed: following == null || _busy ? null : _toggle,
      child: Text(t.follow),
    );
  }
}
