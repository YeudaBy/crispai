import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/toasts.dart';
import '../../l10n/generated/app_localizations.dart';
import '../recipes/domain.dart';
import '../recipes/recipe_repository.dart';
import 'book_store.dart';

/// Copies a cloud recipe into the book on this phone, with its photo and its author's credit,
/// then offers to open the copy. Uses the original amounts even when the page shows the recipe
/// scaled; with no network it keeps the recipe as shown.
Future<void> saveToBook(BuildContext context, WidgetRef ref, RecipeDetail shown) async {
  final t = AppLocalizations.of(context);
  final toaster = AppToaster.of(context);
  final router = GoRouter.of(context);
  try {
    RecipeDetail original;
    try {
      original = await ref.read(recipeRepositoryProvider).recipe(shown.id);
    } catch (_) {
      original = shown;
    }
    final copy = await ref.read(bookStoreProvider).saveFromCloud(original);
    toaster.message(
      t.bookSavedToast,
      action: t.bookSavedOpen,
      onAction: () => router.push('/r/${copy.id}'),
    );
  } catch (_) {
    toaster.error(t.errorGeneric);
  }
}
