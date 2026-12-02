import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_icon.dart';
import '../../l10n/generated/app_localizations.dart';
import 'draft.dart';
import 'draft_actions.dart';
import 'draft_store.dart';
import 'recipe_remote.dart';

final draftProvider = StreamProvider.autoDispose.family<Draft?, String>(
  (ref, localId) => ref.watch(draftStoreProvider).watch(localId),
);

/// Edits one offline draft. Every change is saved on the device after a short pause and then
/// sent by the sync queue; the editor never waits for the network.
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key, required this.localId});
  final String localId;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  static const _pause = Duration(milliseconds: 400);

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _servings = TextEditingController();
  final _servingsUnit = TextEditingController();
  final _prep = TextEditingController();
  final _cook = TextEditingController();
  final _rest = TextEditingController();
  final _ingredients = TextEditingController();
  final _steps = TextEditingController();
  final _tips = TextEditingController();
  List<TextEditingController> get _all => [
    _title,
    _description,
    _servings,
    _servingsUnit,
    _prep,
    _cook,
    _rest,
    _ingredients,
    _steps,
    _tips,
  ];

  String _language = 'he';
  bool _loaded = false;
  bool _leaving = false;
  String? _serverId;
  Timer? _debounce;
  late final DraftActions _actions = ref.read(draftActionsProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final draft = await ref.read(draftStoreProvider).get(widget.localId);
    if (!mounted || draft == null) return;
    _fill(draft.form);
    setState(() => _loaded = true);
  }

  void _fill(DraftForm form) {
    _title.text = form.title;
    _description.text = form.description;
    _servings.text = form.servings;
    _servingsUnit.text = form.servingsUnit;
    _prep.text = form.prepMinutes;
    _cook.text = form.cookMinutes;
    _rest.text = form.restMinutes;
    _ingredients.text = form.ingredients;
    _steps.text = form.steps;
    _tips.text = form.tips;
    _language = form.language;
  }

  DraftForm get _form => DraftForm(
    title: _title.text,
    language: _language,
    description: _description.text,
    servings: _servings.text,
    servingsUnit: _servingsUnit.text,
    prepMinutes: _prep.text,
    cookMinutes: _cook.text,
    restMinutes: _rest.text,
    ingredients: _ingredients.text,
    steps: _steps.text,
    tips: _tips.text,
  );

  void _changed() {
    _debounce?.cancel();
    _debounce = Timer(_pause, _flush);
  }

  /// Writes the form to the device now (if a write is waiting).
  Future<void> _flush() async {
    _debounce?.cancel();
    _debounce = null;
    await _actions.edit(widget.localId, _form);
  }

  @override
  void dispose() {
    if (_debounce?.isActive ?? false) unawaited(_flush());
    _debounce?.cancel();
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _publish() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await _flush();
    await _actions.publish(widget.localId);
    final draft = await ref.read(draftStoreProvider).get(widget.localId);
    if (draft != null && draft.publishRequested && draft.state == SyncState.pending) {
      messenger.showSnackBar(SnackBar(content: Text(t.publishQueued)));
    }
  }

  Future<void> _delete() async {
    final t = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(t.deleteDraftConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.delete)),
        ],
      ),
    );
    if (confirmed != true) return;
    _debounce?.cancel();
    _leaving = true;
    await _actions.delete(widget.localId);
    if (mounted) context.pop();
  }

  Future<void> _loadTheirs() async {
    _debounce?.cancel();
    try {
      final form = await _actions.loadTheirs(widget.localId);
      if (form != null && mounted) setState(() => _fill(form));
    } on SyncFailure {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final draft = ref.watch(draftProvider(widget.localId)).value;
    ref.listen(draftProvider(widget.localId), (previous, next) {
      final current = next.value;
      if (current != null) {
        _serverId = current.serverId;
        return;
      }
      // The row is removed once a publish went through: show the published recipe.
      if (!_leaving && previous?.value?.publishRequested == true && _serverId != null) {
        _leaving = true;
        context.pushReplacement('/r/$_serverId');
      }
    });
    final contentDirection = _language == 'he' ? TextDirection.rtl : TextDirection.ltr;
    final conflict = draft?.state == SyncState.conflict;

    Widget field(
      TextEditingController controller,
      String label, {
      bool content = true,
      int? minLines,
      String? hint,
      TextInputType? keyboard,
      TextStyle? style,
    }) => TextField(
      controller: controller,
      onChanged: (_) => _changed(),
      textDirection: content ? contentDirection : null,
      minLines: minLines,
      maxLines: minLines == null ? 1 : null,
      keyboardType: keyboard ?? (minLines == null ? null : TextInputType.multiline),
      style: style,
      decoration: InputDecoration(
        labelText: label,
        helperText: hint,
        helperMaxLines: 3,
        alignLabelWithHint: minLines != null,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(draft?.serverId == null ? t.newRecipe : t.editRecipe),
        actions: [
          IconButton(
            tooltip: t.deleteDraft,
            onPressed: draft == null ? null : _delete,
            icon: AppIcon(TablerIcon.trash, semanticLabel: t.deleteDraft),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: FilledButton(
              onPressed: draft == null || conflict ? null : _publish,
              child: Text(t.publish),
            ),
          ),
        ],
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    if (draft != null) _SyncStatus(draft: draft, onLoadTheirs: _loadTheirs),
                    const SizedBox(height: 8),
                    field(_title, t.editorTitle, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    Text(t.editorLanguage, style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(value: 'he', label: Text(t.languageHe)),
                        ButtonSegment(value: 'en', label: Text(t.languageEn)),
                      ],
                      selected: {_language},
                      onSelectionChanged: (value) {
                        setState(() => _language = value.first);
                        _changed();
                      },
                    ),
                    const SizedBox(height: 16),
                    field(_description, t.editorDescription, minLines: 2),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: field(
                            _servings,
                            t.editorServings,
                            content: false,
                            keyboard: const TextInputType.numberWithOptions(decimal: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(flex: 2, child: field(_servingsUnit, t.editorServingsUnit)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        for (final (i, (c, label)) in [
                          (_prep, t.editorPrep),
                          (_cook, t.editorCook),
                          (_rest, t.editorRest),
                        ].indexed) ...[
                          if (i > 0) const SizedBox(width: 12),
                          Expanded(
                            child: field(c, label, content: false, keyboard: TextInputType.number),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 24),
                    field(_ingredients, t.ingredients, minLines: 6, hint: t.editorIngredientsHint),
                    const SizedBox(height: 24),
                    field(_steps, t.steps, minLines: 6, hint: t.editorStepsHint),
                    const SizedBox(height: 24),
                    field(_tips, t.tips, minLines: 2),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Where the draft is: on the server, waiting on the device, in conflict, or rejected.
class _SyncStatus extends ConsumerWidget {
  const _SyncStatus({required this.draft, required this.onLoadTheirs});
  final Draft draft;
  final VoidCallback onLoadTheirs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    switch (draft.state) {
      case SyncState.conflict:
        return Card(
          color: scheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.syncConflict, style: TextStyle(color: scheme.onErrorContainer)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () => ref.read(draftActionsProvider).keepMine(draft.localId),
                      child: Text(t.keepMine),
                    ),
                    OutlinedButton(onPressed: onLoadTheirs, child: Text(t.loadTheirs)),
                  ],
                ),
              ],
            ),
          ),
        );
      case SyncState.failed:
        return Card(
          color: scheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              syncErrorText(t, draft.syncError),
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
        );
      case SyncState.pending:
      case SyncState.synced:
        final pending = draft.state == SyncState.pending;
        return Semantics(
          liveRegion: true,
          child: Row(
            children: [
              AppIcon(
                pending ? TablerIcon.offline : TablerIcon.check,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  pending ? t.syncPending : t.syncSynced,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        );
    }
  }
}

String syncErrorText(AppLocalizations t, String? code) => switch (code) {
  'email_not_verified' => t.syncEmailNotVerified,
  'not_ready' => t.syncNotReady,
  _ => t.syncFailed,
};
