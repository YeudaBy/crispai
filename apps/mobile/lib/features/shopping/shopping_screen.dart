import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/drawing.dart';
import '../../app/empty_state.dart';
import '../../app/feedback.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/theme.dart';
import '../../app/toasts.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../saved/saved_screen.dart' show SignedOutPrompt;
import '../social/comments_screen.dart' show textDirectionOf;
import 'shopping_repository.dart';

/// The shopping list, the same one as the website's /shopping: a box to add a line, one list
/// with what is still to buy first, a tick and a remove button on each row, and buttons to clear
/// what was bought or everything. A row added from a recipe says which recipe when tapped.
class ShoppingScreen extends ConsumerStatefulWidget {
  const ShoppingScreen({super.key});

  @override
  ConsumerState<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends ConsumerState<ShoppingScreen> {
  List<ShoppingItem>? _items;
  bool _failed = false;
  bool _adding = false;
  final _text = TextEditingController();

  ShoppingRepository get _repo => ref.read(shoppingRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (ref.read(sessionProvider).value == null) return;
    setState(() => _failed = false);
    try {
      final items = await _repo.list();
      if (mounted) setState(() => _items = items);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _replace(ShoppingItem item) =>
      setState(() => _items = [for (final i in _items!) i.id == item.id ? item : i]);

  Future<void> _toggle(ShoppingItem item) async {
    _replace(item.copyWith(checked: !item.checked));
    try {
      await _repo.setChecked(item.id, !item.checked);
    } catch (_) {
      if (mounted) _replace(item);
    }
  }

  Future<void> _remove(ShoppingItem item) async {
    final before = _items!;
    setState(
      () => _items = [
        for (final i in before)
          if (i.id != item.id) i,
      ],
    );
    try {
      await _repo.remove(item.id);
    } catch (_) {
      if (!mounted) return;
      setState(() => _items = before);
      AppToaster.of(context).error(AppLocalizations.of(context).errorGeneric);
    }
  }

  Future<void> _add() async {
    final value = _text.text.trim();
    if (value.isEmpty || _adding) return;
    setState(() => _adding = true);
    try {
      final added = await _repo.add([value]);
      if (!mounted) return;
      AppFeedback.tick();
      setState(() => _items = [..._items!, ...added]);
      _text.clear();
    } catch (_) {
      if (mounted) AppToaster.of(context).error(AppLocalizations.of(context).shoppingAddFailed);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _clear({required bool checkedOnly}) async {
    final t = AppLocalizations.of(context);
    if (!checkedOnly &&
        !await confirmAction(
          context,
          message: t.shoppingClearAllConfirm,
          confirm: t.delete,
          destructive: true,
        )) {
      return;
    }
    if (!mounted) return;
    final before = _items!;
    setState(
      () => _items = checkedOnly
          ? [
              for (final i in before)
                if (!i.checked) i,
            ]
          : [],
    );
    try {
      await _repo.clear(checkedOnly: checkedOnly);
    } catch (_) {
      if (!mounted) return;
      setState(() => _items = before);
      AppToaster.of(context).error(t.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final signedIn = ref.watch(sessionProvider).value != null;
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(t.shoppingTitle)),
      body: !signedIn
          ? SignedOutPrompt(message: t.shoppingSignIn)
          : items == null
          ? Center(
              child: _failed
                  ? ShadButton.outline(onPressed: _load, child: Text(t.retry))
                  : const SteamLoader(),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  _NewItem(controller: _text, busy: _adding, onAdd: _add),
                  const SizedBox(height: 24),
                  if (items.isEmpty)
                    EmptyState(
                      art: EmptyArt.shopping,
                      title: t.shoppingEmptyTitle,
                      body: t.shoppingEmptyBody,
                    )
                  else ...[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.surface,
                        border: Border.all(color: p.line),
                        borderRadius: BorderRadius.circular(kRadius),
                      ),
                      child: Column(
                        children: [
                          // Things still to buy first; the order is otherwise the list's own.
                          for (final (i, item) in [
                            ...items.where((i) => !i.checked),
                            ...items.where((i) => i.checked),
                          ].indexed) ...[
                            if (i > 0) Divider(height: 1, color: p.line),
                            ShoppingRow(
                              key: ValueKey(item.id),
                              item: item,
                              onToggle: () => _toggle(item),
                              onRemove: () => _remove(item),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (items.any((i) => i.checked))
                          ShadButton.outline(
                            onPressed: () => _clear(checkedOnly: true),
                            child: Text(t.shoppingClearChecked),
                          ),
                        ShadButton.ghost(
                          onPressed: () => _clear(checkedOnly: false),
                          foregroundColor: p.danger,
                          child: Text(t.shoppingClearAll),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _NewItem extends StatelessWidget {
  const _NewItem({required this.controller, required this.busy, required this.onAdd});
  final TextEditingController controller;
  final bool busy;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => TextField(
              controller: controller,
              maxLength: shoppingTextMax,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onAdd(),
              textDirection: value.text.isEmpty ? null : textDirectionOf(value.text),
              decoration: InputDecoration(
                hintText: t.shoppingNewItem,
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        ShadButton(
          height: kControlHeight,
          enabled: !busy,
          onPressed: onAdd,
          leading: const AppIcon(TablerIcon.plus, size: 18),
          child: Text(t.shoppingAddItem),
        ),
      ],
    );
  }
}

/// One line: a tick box, the text (struck out once bought), and a remove button. A line that
/// came from a recipe opens a small sheet about that recipe when its text is tapped.
class ShoppingRow extends StatelessWidget {
  const ShoppingRow({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onRemove,
  });
  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final text = Text(
      item.text,
      textDirection: textDirectionOf(item.text),
      style: TextStyle(
        fontSize: 15,
        height: 1.45,
        color: item.checked ? p.inkMuted : p.ink,
        decoration: item.checked ? TextDecoration.lineThrough : null,
        decorationColor: p.inkMuted,
      ),
    );
    final box = Semantics(
      label: item.text,
      checked: item.checked,
      child: SizedBox.square(
        dimension: kControlHeight,
        child: Center(
          child: AppCheckBox(
            value: item.checked,
            onChanged: (_) {
              AppFeedback.tick();
              onToggle();
            },
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, end: 4),
      child: Row(
        children: [
          box,
          Expanded(
            child: item.recipeId == null
                ? InkWell(
                    onTap: () {
                      AppFeedback.tick();
                      onToggle();
                    },
                    excludeFromSemantics: true,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: kControlHeight),
                      child: Align(alignment: AlignmentDirectional.centerStart, child: text),
                    ),
                  )
                : Semantics(
                    button: true,
                    label: t.shoppingAboutItem(item.text),
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => showItemSource(context, item),
                      borderRadius: BorderRadius.circular(8),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: kControlHeight),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Align(alignment: AlignmentDirectional.centerStart, child: text),
                        ),
                      ),
                    ),
                  ),
          ),
          IconButton(
            tooltip: t.shoppingRemoveItem(item.text),
            onPressed: onRemove,
            icon: AppIcon(TablerIcon.close, size: 18, color: p.inkMuted),
          ),
        ],
      ),
    );
  }
}

/// Where a line came from: the recipe's title as it was when added, the day it was added, and a
/// button to open the recipe. The website shows the same card in a popover.
Future<void> showItemSource(BuildContext context, ShoppingItem item) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    final theme = Theme.of(context);
    final title = item.recipeTitle ?? '';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.shoppingFromRecipe,
              style: theme.textTheme.bodySmall?.copyWith(
                color: p.inkMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(title, textDirection: textDirectionOf(title), style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              t.shoppingAddedOn(DateFormat.MMMMd('he').format(item.createdAt.toLocal())),
              style: theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted),
            ),
            const SizedBox(height: 16),
            ShadButton(
              height: kControlHeight,
              onPressed: () {
                Navigator.of(context).pop();
                context.push('/r/${item.recipeId}');
              },
              child: Text(t.shoppingOpenRecipe),
            ),
          ],
        ),
      ),
    );
  },
);

/// Adds [texts] to the shopping list from a recipe and says how it went, with a way to the list.
/// Returns true when the lines are on the list (new or already there). [recipeId] is null for a
/// recipe that lives only on this phone.
Future<bool> addToShoppingList(
  BuildContext context,
  WidgetRef ref,
  List<String> texts, {
  String? recipeId,
}) async {
  final t = AppLocalizations.of(context);
  final toaster = AppToaster.of(context);
  final router = GoRouter.of(context);
  if (ref.read(sessionProvider).value == null) {
    toaster.message(t.shoppingSignIn, action: t.signIn, onAction: () => router.push('/login'));
    return false;
  }
  if (texts.isEmpty) {
    toaster.message(t.shoppingNothingMissing);
    return false;
  }
  try {
    final rows = await ref.read(shoppingRepositoryProvider).add(texts, recipeId: recipeId);
    AppFeedback.success();
    toaster.message(
      switch (rows.length) {
        0 => t.shoppingAlreadyThere,
        1 => t.shoppingAdded,
        final n => t.shoppingAddedMany(n),
      },
      action: t.shoppingView,
      onAction: () => router.push('/shopping'),
    );
    return true;
  } catch (_) {
    toaster.error(t.shoppingAddFailed);
    return false;
  }
}
