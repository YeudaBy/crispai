import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../recipes/recipe_grid.dart';
import '../recipes/recipe_repository.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final viewer = ref.watch(sessionProvider).value;
    final repo = ref.watch(recipeRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.tabSaved)),
      body: viewer == null
          ? SignedOutPrompt(message: t.savedSignedOut)
          : PagedRecipeGrid(
              key: ValueKey(viewer.id),
              load: (cursor) => repo.saved(cursor: cursor),
              empty: t.savedEmpty,
            ),
    );
  }
}

class SignedOutPrompt extends StatelessWidget {
  const SignedOutPrompt({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => context.push('/login'), child: Text(t.signIn)),
            TextButton(onPressed: () => context.push('/register'), child: Text(t.signUp)),
          ],
        ),
      ),
    );
  }
}
