import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../recipes/recipe_repository.dart';
import 'social_repository.dart';
import '../../app/controls.dart';
import '../../app/toasts.dart';

/// Lets the viewer put [recipeId] in their collections or start a new one.
Future<void> showCollectionsSheet(BuildContext context, String recipeId) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CollectionsSheet(recipeId: recipeId),
    );

class CollectionsSheet extends ConsumerStatefulWidget {
  const CollectionsSheet({super.key, required this.recipeId});
  final String recipeId;

  @override
  ConsumerState<CollectionsSheet> createState() => _CollectionsSheetState();
}

class _CollectionsSheetState extends ConsumerState<CollectionsSheet> {
  List<CollectionEntry>? _collections;
  final _busy = <String>{};
  final _name = TextEditingController();
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await ref.read(socialRepositoryProvider).collections(widget.recipeId);
      if (mounted) setState(() => _collections = list);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _toggle(CollectionEntry entry, bool add) async {
    setState(() => _busy.add(entry.id));
    try {
      if (entry.isDefault) {
        // "Saved" also feeds the offline library, so it goes through the recipe repository.
        await ref.read(recipeRepositoryProvider).setSaved(widget.recipeId, add);
      } else {
        await ref.read(socialRepositoryProvider).setInCollection(entry.id, widget.recipeId, add);
      }
      await _load();
    } catch (_) {
      if (mounted) {
        AppToaster.of(context).error(AppLocalizations.of(context).errorGeneric);
      }
    } finally {
      if (mounted) setState(() => _busy.remove(entry.id));
    }
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    try {
      final social = ref.read(socialRepositoryProvider);
      final created = await social.createCollection(name);
      await social.setInCollection(created.id, widget.recipeId, true);
      _name.clear();
      await _load();
    } catch (_) {
      if (mounted) {
        AppToaster.of(context).error(AppLocalizations.of(context).errorGeneric);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final collections = _collections;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(t.addToCollection, style: Theme.of(context).textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
            if (collections == null)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: _failed ? Text(t.errorGeneric) : const CircularProgressIndicator(),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final c in collections)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: AppCheckRow(
                          value: c.containsRecipe,
                          onChanged: _busy.contains(c.id) ? null : (v) => _toggle(c, v),
                          label: c.isDefault ? t.tabSaved : c.name,
                        ),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _name,
                      maxLength: 80,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _create(),
                      decoration: InputDecoration(
                        labelText: t.newCollection,
                        hintText: t.newCollectionHint,
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ShadButton(onPressed: _create, child: Text(t.create)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
