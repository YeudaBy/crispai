import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/drawing.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../recipes/recipe_grid.dart';
import '../library/offline_library.dart';
import '../recipes/recipe_repository.dart';

class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  @override
  void initState() {
    super.initState();
    final viewer = ref.read(sessionProvider).value;
    if (viewer != null) refreshOfflineLibrary(ref, viewer.id);
  }

  @override
  Widget build(BuildContext context) {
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
              emptyBody: t.savedEmptyBody,
              emptyArt: EmptyArt.saved,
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
            ShadButton(onPressed: () => context.push('/login'), child: Text(t.signIn)),
            ShadButton.ghost(onPressed: () => context.push('/register'), child: Text(t.signUp)),
          ],
        ),
      ),
    );
  }
}
