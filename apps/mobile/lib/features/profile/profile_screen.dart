import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../editor/drafts_screen.dart';
import '../recipes/recipe_grid.dart';
import '../recipes/recipe_repository.dart';
import '../saved/saved_screen.dart';
import 'account_deletion.dart';

enum _AccountAction { delete }

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final viewer = ref.watch(sessionProvider).value;
    if (viewer == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.tabProfile)),
        body: SignedOutPrompt(message: t.profileSignedOut),
      );
    }
    final repo = ref.watch(recipeRepositoryProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(viewer.displayName),
        actions: [
          IconButton(
            tooltip: t.drafts,
            onPressed: () => context.push('/drafts'),
            icon: AppIcon(TablerIcon.notes, semanticLabel: t.drafts),
          ),
          TextButton(
            onPressed: () => ref.read(sessionProvider.notifier).signOut(),
            child: Text(t.signOut),
          ),
          PopupMenuButton<_AccountAction>(
            tooltip: t.accountMenu,
            icon: AppIcon(TablerIcon.settings, semanticLabel: t.accountMenu),
            onSelected: (_) => _confirmDelete(context, ref, viewer.id),
            itemBuilder: (_) => [
              PopupMenuItem(value: _AccountAction.delete, child: Text(t.deleteAccount)),
            ],
          ),
        ],
      ),
      floatingActionButton: NewRecipeButton(ownerId: viewer.id),
      body: PagedRecipeGrid(
        key: ValueKey(viewer.id),
        header: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '@${viewer.handle}',
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${t.recipesCount(viewer.recipeCount)} · ${t.followersCount(viewer.followerCount)}',
              ),
            ],
          ),
        ),
        load: (cursor) => repo.byAuthor(viewer.handle, cursor: cursor),
        empty: t.emptyRecipes,
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, String ownerId) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deleteAccount),
        content: Text(t.deleteAccountConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.deleteAccount),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(accountDeletionProvider).deleteMine(ownerId);
      messenger.showSnackBar(SnackBar(content: Text(t.accountDeleted)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.errorGeneric)));
    }
  }
}
