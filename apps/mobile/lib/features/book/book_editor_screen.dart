import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/toasts.dart';
import '../../core/image_files.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../editor/draft.dart';
import '../editor/draft_actions.dart';
import '../editor/draft_store.dart';
import '../profile/photo_cropper.dart';
import '../profile/profile_photos.dart' show photoChooserProvider;
import 'book_screen.dart';
import 'book_store.dart';

/// Edits a recipe in the user's book on this phone. Every change is stored on the device after a
/// short pause; nothing here touches the network, except "publish", which hands an own recipe to
/// the regular editor as a draft.
class BookEditorScreen extends ConsumerStatefulWidget {
  const BookEditorScreen({super.key, required this.id, this.isNew = false});
  final String id;

  /// Opened right after "new recipe": a recipe left empty is removed again.
  final bool isNew;

  @override
  ConsumerState<BookEditorScreen> createState() => _BookEditorScreenState();
}

class _BookEditorScreenState extends ConsumerState<BookEditorScreen> {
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
  bool _deleted = false;
  Timer? _debounce;
  late final BookStore _store = ref.read(bookStoreProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final entry = await _store.get(widget.id);
    if (!mounted || entry == null) return;
    final form = entry.editableForm;
    _title.text = form.title;
    _description.text = form.description;
    _servings.text = form.servings;
    _servingsUnit.text = form.servingsUnit == 'servings' ? '' : form.servingsUnit;
    _prep.text = form.prepMinutes;
    _cook.text = form.cookMinutes;
    _rest.text = form.restMinutes;
    _ingredients.text = form.ingredients;
    _steps.text = form.steps;
    _tips.text = form.tips;
    _language = form.language;
    setState(() => _loaded = true);
  }

  DraftForm get _form => DraftForm(
    title: _title.text,
    language: _language,
    description: _description.text,
    servings: _servings.text,
    // An empty unit is the plain "servings".
    servingsUnit: _servingsUnit.text.trim().isEmpty ? 'servings' : _servingsUnit.text,
    prepMinutes: _prep.text,
    cookMinutes: _cook.text,
    restMinutes: _rest.text,
    ingredients: _ingredients.text,
    steps: _steps.text,
    tips: _tips.text,
  );

  /// The recipe has a photo, as last built. Kept here because [_empty] is also read in
  /// dispose, when ref can no longer be used.
  bool _hasPhoto = false;

  /// Nothing written and no photo (a photo shared into the app counts as a start).
  bool get _empty =>
      !_hasPhoto &&
      _title.text.trim().isEmpty &&
      _ingredients.text.trim().isEmpty &&
      _steps.text.trim().isEmpty &&
      _description.text.trim().isEmpty;

  void _changed() {
    _debounce?.cancel();
    _debounce = Timer(_pause, _flush);
  }

  Future<void> _flush() async {
    _debounce?.cancel();
    _debounce = null;
    if (_loaded && !_deleted) await _store.edit(widget.id, _form);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    if (_loaded && !_deleted) {
      // A new recipe left empty is not kept; anything else is saved as it stands.
      if (widget.isNew && _empty) {
        unawaited(_store.delete(widget.id));
      } else {
        unawaited(_store.edit(widget.id, _form));
      }
    }
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _done() async {
    await _flush();
    if (!mounted) return;
    if (widget.isNew && !_empty) {
      context.pushReplacement('/r/${widget.id}');
    } else {
      context.pop();
    }
  }

  Future<void> _delete() async {
    final t = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      message: t.bookDeleteConfirm,
      confirm: t.delete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    _debounce?.cancel();
    _deleted = true;
    await _store.delete(widget.id);
    if (!mounted) return;
    // The recipe page under this one shows a recipe that is gone: leave it too.
    context.go('/saved?view=book');
  }

  /// Hands an own recipe to the regular editor as a draft to publish. The book keeps its copy.
  Future<void> _publish() async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    final viewer = ref.read(sessionProvider).value;
    if (viewer == null) {
      toaster.message(t.signInToAct, action: t.signIn, onAction: () => context.push('/login'));
      return;
    }
    await _flush();
    final draft = await ref.read(draftStoreProvider).create(ownerId: viewer.id, form: _form);
    ref.read(draftActionsProvider).resume();
    if (!mounted) return;
    toaster.message(t.bookPublishNote);
    await context.push('/drafts/${draft.localId}');
  }

  Future<void> _choosePhoto() async {
    final t = AppLocalizations.of(context);
    final bytes = await ref.read(photoChooserProvider)(context, CropShape.photo, t.bookPhotoTitle);
    if (bytes == null) return;
    await _store.setPhoto(widget.id, bytes);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final entry = ref.watch(bookEntryProvider(widget.id)).value;
    _hasPhoto = entry?.recipe.coverUrl != null;
    final contentDirection = _language == 'he' ? TextDirection.rtl : TextDirection.ltr;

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
        title: Text(widget.isNew ? t.newRecipe : t.editRecipe),
        actions: [
          IconButton(
            tooltip: t.bookDelete,
            onPressed: entry == null ? null : _delete,
            icon: AppIcon(TablerIcon.trash, semanticLabel: t.bookDelete),
          ),
          if (entry?.ownRecipe ?? false)
            PopupMenuButton<void>(
              tooltip: t.moreActions,
              icon: AppIcon(TablerIcon.more, semanticLabel: t.moreActions),
              itemBuilder: (_) => [
                PopupMenuItem(
                  onTap: _publish,
                  child: Row(
                    children: [
                      const AppIcon(TablerIcon.website, size: 20),
                      const SizedBox(width: 12),
                      Flexible(child: Text(t.bookPublish)),
                    ],
                  ),
                ),
              ],
            ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: ShadButton(
              enabled: entry != null,
              onPressed: entry == null ? null : _done,
              child: Text(t.bookDone),
            ),
          ),
        ],
      ),
      body: !_loaded
          ? const CenteredLoader()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    const _SavedOnDevice(),
                    const SizedBox(height: 12),
                    _PhotoField(
                      url: entry?.recipe.coverUrl,
                      onChoose: _choosePhoto,
                      onRemove: () => _store.setPhoto(widget.id, null),
                    ),
                    const SizedBox(height: 16),
                    field(_title, t.editorTitle, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    Text(t.editorLanguage, style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    AppSegmented<String>(
                      value: _language,
                      options: [('he', t.languageHe, null), ('en', t.languageEn, null)],
                      onChanged: (value) {
                        setState(() => _language = value);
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
                        Expanded(
                          flex: 2,
                          child: field(_servingsUnit, t.editorServingsUnit, hint: t.recipeServings),
                        ),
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
                    field(_steps, t.steps, minLines: 6, hint: t.bookStepsHint),
                    const SizedBox(height: 24),
                    field(_tips, t.tips, minLines: 2),
                  ],
                ),
              ),
            ),
    );
  }
}

/// "Saved on this phone": the book editor has no sync state, only this.
class _SavedOnDevice extends StatelessWidget {
  const _SavedOnDevice();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        AppIcon(TablerIcon.check, size: 18, color: muted),
        const SizedBox(width: 6),
        Flexible(
          child: Text(t.bookEditorSaved, style: TextStyle(color: muted)),
        ),
      ],
    );
  }
}

/// The recipe's photo, 4:3 like the recipe page, with add / change / remove.
class _PhotoField extends StatelessWidget {
  const _PhotoField({required this.url, required this.onChoose, required this.onRemove});
  final String? url;
  final VoidCallback onChoose;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final url = this.url;
    if (url == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: ShadButton.outline(
          onPressed: onChoose,
          leading: const AppIcon(TablerIcon.photo, size: 18),
          child: Text(t.bookPhotoAdd),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: ColoredBox(
              color: p.inkMuted.withValues(alpha: 0.08),
              child: RecipeImage(url, semanticLabel: t.bookPhotoTitle),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ShadButton.outline(onPressed: onChoose, child: Text(t.bookPhotoChange)),
            ShadButton.ghost(onPressed: onRemove, child: Text(t.bookPhotoRemove)),
          ],
        ),
      ],
    );
  }
}
