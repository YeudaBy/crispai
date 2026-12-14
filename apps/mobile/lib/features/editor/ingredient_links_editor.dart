import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../app/ingredient_picture.dart';
import '../../app/palette.dart';

import 'package:crispai_api/crispai_api.dart' as api;

import '../../core/api.dart';
import '../../l10n/generated/app_localizations.dart';
import 'draft.dart';

/// Searches the ingredient catalog for the picker.
typedef IngredientSearch = Future<List<DraftIngredientLink>> Function(String query);

/// Adds an ingredient the catalog lacks. The author sees it at once, others after approval.
typedef IngredientAdd = Future<DraftIngredientLink> Function(String name);

DraftIngredientLink _link(api.IngredientRef i) =>
    DraftIngredientLink(id: i.id, name: i.name, imageUrl: i.imageUrl, pending: i.pending ?? false);

final ingredientSearchProvider = Provider<IngredientSearch>((ref) {
  final client = ref.watch(apiProvider);
  return (query) async {
    final response = await client.getIngredientsApi().ingredientsList(q: query, limit: 8);
    final items = response.data;
    if (items == null) return const [];
    return [for (final i in items) _link(i)];
  };
});

final ingredientAddProvider = Provider<IngredientAdd>((ref) {
  final client = ref.watch(apiProvider);
  return (name) async {
    final response = await client.getIngredientsApi().ingredientsSuggest(
      ingredientSuggestIn: api.IngredientSuggestIn((b) => b..name = name),
    );
    final item = response.data;
    if (item == null) throw StateError('empty response');
    return _link(item);
  };
});

/// Same name, ignoring case and extra spaces.
bool sameIngredientName(String a, String b) {
  String clean(String value) => value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  return clean(a) == clean(b);
}

/// What one ingredient line is linked to, as the editor shows it.
sealed class LineLink {
  const LineLink();
}

/// Linked to a catalog ingredient.
class Linked extends LineLink {
  const Linked(this.ingredient);
  final DraftIngredientLink ingredient;
}

/// The author said the line is not a catalog ingredient.
class NotLinked extends LineLink {
  const NotLinked();
}

/// A new or changed line: the server picks its ingredient when the draft is saved.
class PendingLink extends LineLink {
  const PendingLink();
}

/// The line's link: the pick made in this editor, else what the last save left on the line.
LineLink lineLink(String key, Map<String, DraftIngredientLink?> picks, DraftBase? base) {
  if (picks.containsKey(key)) {
    final pick = picks[key];
    return pick == null ? const NotLinked() : Linked(pick);
  }
  final saved = savedIngredient(key, base);
  if (saved == null) return const PendingLink();
  if (saved.ingredient case final ingredient?) return Linked(ingredient);
  return const NotLinked();
}

/// The saved line with this text, if the line is unchanged since the last save.
BaseIngredient? savedIngredient(String key, DraftBase? base) {
  for (final section in base?.ingredientSections ?? const <BaseSection<BaseIngredient>>[]) {
    for (final item in section.items) {
      if (item.rawText.trim() == key) return item;
    }
  }
  return null;
}

/// Under the ingredients field: each line with the catalog ingredient Crispi linked it to, and a
/// button to pick another one.
class IngredientLinksEditor extends StatelessWidget {
  const IngredientLinksEditor({
    super.key,
    required this.lines,
    required this.picks,
    required this.base,
    required this.direction,
    required this.onPick,
  });

  /// The ingredient lines, trimmed (see `ingredientLineKeys`).
  final List<String> lines;
  final Map<String, DraftIngredientLink?> picks;
  final DraftBase? base;

  /// The recipe's own direction, for the line text.
  final TextDirection direction;
  final void Function(String line) onPick;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final muted = theme.textTheme.bodySmall?.copyWith(color: p.inkMuted);
    // A line written twice is listed once: both copies share one pick.
    final unique = lines.toSet().toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(t.ingredientLinksTitle, style: theme.textTheme.labelLarge),
        ),
        const SizedBox(height: 4),
        Text(unique.isEmpty ? t.ingredientLinksEmpty : t.ingredientLinksHint, style: muted),
        for (final line in unique) ...[
          const SizedBox(height: 8),
          _LineRow(
            line: line,
            link: lineLink(line, picks, base),
            direction: direction,
            onPick: () => onPick(line),
          ),
        ],
      ],
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.line,
    required this.link,
    required this.direction,
    required this.onPick,
  });

  final String line;
  final LineLink link;
  final TextDirection direction;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final status = switch (link) {
      Linked(:final ingredient) when ingredient.pending => t.ingredientPendingName(ingredient.name),
      Linked(:final ingredient) => ingredient.name,
      NotLinked() => t.ingredientNotLinked,
      PendingLink() => t.ingredientLinkPending,
    };
    final picture = switch (link) {
      Linked(ingredient: DraftIngredientLink(imageUrl: final url?)) => IngredientPicture(url: url),
      _ => _EmptyTile(pending: link is PendingLink),
    };
    return Material(
      color: p.surface2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: p.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        label: t.ingredientLinkLabel(line, status),
        excludeSemantics: true,
        child: InkWell(
          onTap: onPick,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 8, 8),
              child: Row(
                children: [
                  picture,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          line,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: direction,
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: link is Linked ? p.ink : p.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    t.ingredientLinkChange,
                    style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tile where the drawing goes, for a line with no ingredient (yet).
class _EmptyTile extends StatelessWidget {
  const _EmptyTile({required this.pending});
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(Theme.of(context).brightness);
    return ExcludeSemantics(
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: p.line),
        ),
        alignment: Alignment.center,
        child: AppIcon(pending ? TablerIcon.clock : TablerIcon.minus, size: 16, color: p.inkMuted),
      ),
    );
  }
}

/// The author's answer in the picker.
sealed class IngredientPick {
  const IngredientPick();
}

class PickedIngredient extends IngredientPick {
  const PickedIngredient(this.ingredient);
  final DraftIngredientLink ingredient;
}

class PickedNone extends IngredientPick {
  const PickedNone();
}

/// Opens the picker for one line. Null when the author closed it without choosing.
Future<IngredientPick?> showIngredientPicker(
  BuildContext context, {
  required String line,
  required String query,
  required TextDirection direction,
}) => showModalBottomSheet<IngredientPick>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => IngredientPicker(line: line, query: query, direction: direction),
);

class IngredientPicker extends ConsumerStatefulWidget {
  const IngredientPicker({
    super.key,
    required this.line,
    required this.query,
    required this.direction,
  });

  final String line;

  /// What the search starts from: the ingredient's name as the server read it.
  final String query;
  final TextDirection direction;

  @override
  ConsumerState<IngredientPicker> createState() => _IngredientPickerState();
}

class _IngredientPickerState extends ConsumerState<IngredientPicker> {
  static const _pause = Duration(milliseconds: 250);

  late final _query = TextEditingController(text: widget.query);
  Timer? _debounce;
  List<DraftIngredientLink>? _found;
  bool _failed = false;
  int _asked = 0;
  bool _adding = false;
  bool _addFailed = false;

  Future<void> _add(String name) async {
    setState(() {
      _adding = true;
      _addFailed = false;
    });
    try {
      final item = await ref.read(ingredientAddProvider)(name);
      if (!mounted) return;
      Navigator.of(context).pop(PickedIngredient(item));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _adding = false;
        _addFailed = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    unawaited(_search());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _typed(String _) {
    _debounce?.cancel();
    _debounce = Timer(_pause, () => unawaited(_search()));
  }

  Future<void> _search() async {
    final query = _query.text.trim();
    final asked = ++_asked;
    if (query.isEmpty) {
      setState(() {
        _found = const [];
        _failed = false;
      });
      return;
    }
    try {
      final found = await ref.read(ingredientSearchProvider)(query);
      if (!mounted || asked != _asked) return;
      setState(() {
        _found = found;
        _failed = false;
      });
    } catch (_) {
      if (!mounted || asked != _asked) return;
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final found = _found;
    final query = _query.text.trim();
    final canAdd =
        found != null &&
        !_failed &&
        query.isNotEmpty &&
        !found.any((item) => sameIngredientName(item.name, query));
    final muted = theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(t.ingredientPickerTitle, style: theme.textTheme.titleMedium),
                    ),
                    Text(
                      widget.line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: widget.direction,
                      style: muted,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _query,
                      autofocus: true,
                      onChanged: _typed,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => unawaited(_search()),
                      decoration: InputDecoration(
                        labelText: t.ingredientSearch,
                        prefixIcon: const AppIcon(TablerIcon.search, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 8),
                  children: [
                    if (_failed)
                      _Note(text: t.ingredientSearchFailed)
                    else if (found == null)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (found.isEmpty && _query.text.trim().isNotEmpty)
                      _Note(text: t.ingredientNoResults),
                    for (final item in found ?? const <DraftIngredientLink>[])
                      ListTile(
                        minTileHeight: 56,
                        leading: item.imageUrl == null
                            ? const SizedBox.square(dimension: 36)
                            : IngredientPicture(url: item.imageUrl!),
                        title: Text(item.name),
                        subtitle: item.pending ? Text(t.ingredientPending) : null,
                        onTap: () => Navigator.of(context).pop(PickedIngredient(item)),
                      ),
                    if (canAdd)
                      ListTile(
                        minTileHeight: 56,
                        enabled: !_adding,
                        leading: SizedBox.square(
                          dimension: 36,
                          child: Center(
                            child: _adding
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const AppIcon(TablerIcon.plus, size: 18),
                          ),
                        ),
                        title: Text(t.ingredientAdd(query)),
                        subtitle: Text(t.ingredientAddHint),
                        onTap: () => unawaited(_add(query)),
                      ),
                    if (_addFailed) _Note(text: t.ingredientAddFailed),
                    const Divider(),
                    ListTile(
                      minTileHeight: 56,
                      leading: const SizedBox.square(
                        dimension: 36,
                        child: Center(child: AppIcon(TablerIcon.minus, size: 18)),
                      ),
                      title: Text(t.ingredientPickNone),
                      subtitle: Text(t.ingredientPickNoneHint),
                      onTap: () => Navigator.of(context).pop(const PickedNone()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppPalette.of(theme.brightness).inkMuted,
          ),
        ),
      ),
    );
  }
}
