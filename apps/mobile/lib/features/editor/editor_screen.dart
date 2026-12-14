import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/app_icon.dart';
import '../../app/controls.dart';
import '../../app/feedback.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/toasts.dart';
import '../../core/image_files.dart';
import '../../core/media_upload.dart';
import '../../l10n/generated/app_localizations.dart';
import '../profile/photo_cropper.dart';
import '../profile/profile_photos.dart';
import 'draft.dart';
import 'draft_actions.dart';
import 'draft_store.dart';
import 'ingredient_links_editor.dart';
import 'recipe_in.dart';
import 'recipe_remote.dart';
import 'step_media_editor.dart';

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
  String? _coverId;
  String? _coverUrl;
  bool _coverBusy = false;

  /// Each step's photo or video, by step text; see [DraftForm.stepMedia].
  Map<String, DraftStepMedia?> _stepMedia = const {};

  /// The author's ingredient picks, by line; see [DraftForm.ingredientLinks].
  Map<String, DraftIngredientLink?> _ingredientLinks = const {};

  /// The steps text the media map was last matched to, to follow a step when it is edited.
  String _stepsText = '';
  String? _stepBusy;
  bool _stepBusyVideo = false;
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
    _coverId = form.coverMediaId;
    _coverUrl = form.coverUrl;
    _stepMedia = form.stepMedia;
    _ingredientLinks = form.ingredientLinks;
    _stepsText = form.steps;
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
    coverMediaId: _coverId,
    coverUrl: _coverUrl,
    stepMedia: _stepMedia,
    ingredientLinks: _currentLinks,
  );

  /// The picks for lines that are still in the ingredients text.
  Map<String, DraftIngredientLink?> get _currentLinks {
    if (_ingredientLinks.isEmpty) return _ingredientLinks;
    final lines = ingredientLineKeys(_ingredients.text).toSet();
    return {
      for (final e in _ingredientLinks.entries)
        if (lines.contains(e.key)) e.key: e.value,
    };
  }

  /// Lets the author pick the catalog ingredient for one line, or say it has none.
  Future<void> _pickIngredient(String line, DraftBase? base, TextDirection direction) async {
    final saved = savedIngredient(line, base);
    var query = saved?.name ?? '';
    if (query.isEmpty) {
      try {
        final parsed = await ref.read(recipeRemoteProvider).parseIngredients(line);
        query = parsed.isEmpty ? line : parsed.first.name;
      } catch (_) {
        query = line;
      }
      if (!mounted) return;
    }
    final pick = await showIngredientPicker(
      context,
      line: line,
      query: query,
      direction: direction,
    );
    if (pick == null || !mounted) return;
    setState(() {
      _ingredientLinks = {
        ..._ingredientLinks,
        line: switch (pick) {
          PickedIngredient(:final ingredient) => ingredient,
          PickedNone() => null,
        },
      };
    });
    _changed();
  }

  /// Picks a photo, lets the cook frame it at 4:3, and uploads it. The draft keeps only its id.
  Future<void> _chooseCover() async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    final bytes = await ref.read(photoChooserProvider)(context, CropShape.photo, t.cropCover);
    if (bytes == null || !mounted) return;
    setState(() => _coverBusy = true);
    try {
      final photo = await ref
          .read(mediaUploaderProvider)
          .uploadImage(bytes, contentType: 'image/png');
      if (!mounted) return;
      setState(() {
        _coverId = photo.id;
        _coverUrl = photo.url;
      });
      _changed();
      AppFeedback.confirm();
    } catch (_) {
      AppFeedback.warning();
      toaster.error(t.photoFailed);
    } finally {
      if (mounted) setState(() => _coverBusy = false);
    }
  }

  void _removeCover() {
    setState(() {
      _coverId = '';
      _coverUrl = null;
    });
    _changed();
  }

  /// Keeps each photo or video on its step while the steps text is edited.
  void _stepsChanged() {
    final now = _steps.text;
    setState(() {
      _stepMedia = moveStepMedia(_stepsText, now, _stepMedia);
      _stepsText = now;
    });
    _changed();
  }

  Future<void> _stepPhoto(StepEntry step) async {
    final t = AppLocalizations.of(context);
    final bytes = await ref.read(photoChooserProvider)(context, CropShape.photo, t.cropStepPhoto);
    if (bytes == null || !mounted) return;
    await _uploadStep(
      step,
      video: false,
      upload: (uploader) => uploader.uploadStepMedia(
        Stream.value(bytes),
        size: bytes.length,
        contentType: 'image/png',
      ),
    );
  }

  Future<void> _stepVideo(StepEntry step) async {
    final picked = await ref.read(stepVideoChooserProvider)();
    if (picked == null || !mounted) return;
    await _uploadStep(
      step,
      video: true,
      upload: (uploader) {
        final type = picked.contentType;
        if (type == null) throw const UploadFailed('unsupported');
        if (picked.size > maxStepVideoBytes) throw const UploadFailed('too big');
        return uploader.uploadStepMedia(picked.open(), size: picked.size, contentType: type);
      },
    );
  }

  Future<void> _uploadStep(
    StepEntry step, {
    required bool video,
    required Future<UploadedMedia> Function(MediaUploader uploader) upload,
  }) async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    setState(() {
      _stepBusy = step.key;
      _stepBusyVideo = video;
    });
    try {
      final out = await upload(ref.read(mediaUploaderProvider));
      if (!mounted) return;
      // The steps may have been edited while it uploaded: follow the step by its place.
      final now = stepEntries(_steps.text);
      final key = now.any((s) => s.key == step.key)
          ? step.key
          : (step.number <= now.length ? now[step.number - 1].key : null);
      if (key == null) return;
      setState(() {
        _stepMedia = {
          ..._stepMedia,
          key: DraftStepMedia(
            id: out.id,
            isVideo: out.isVideo,
            posterUrl: out.posterUrl,
            durationMs: out.durationMs,
          ),
        };
      });
      _changed();
      AppFeedback.confirm();
    } catch (error) {
      AppFeedback.warning();
      toaster.error(stepUploadError(t, error, video: video));
    } finally {
      if (mounted) setState(() => _stepBusy = null);
    }
  }

  void _removeStepMedia(StepEntry step) {
    setState(() => _stepMedia = {..._stepMedia, step.key: null});
    _changed();
  }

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
    final toaster = AppToaster.of(context);
    await _flush();
    await _actions.publish(widget.localId);
    final draft = await ref.read(draftStoreProvider).get(widget.localId);
    if (draft != null && draft.publishRequested && draft.state == SyncState.pending) {
      toaster.message(t.publishQueued);
    }
  }

  Future<void> _delete() async {
    final t = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      message: t.deleteDraftConfirm,
      confirm: t.delete,
      destructive: true,
    );
    if (!confirmed) return;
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
        AppToaster.of(context).error(AppLocalizations.of(context).errorGeneric);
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
      ValueChanged<String>? onChanged,
      String? hint,
      TextInputType? keyboard,
      TextStyle? style,
    }) => TextField(
      controller: controller,
      onChanged: onChanged ?? (_) => _changed(),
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
            child: ShadButton(
              enabled: !(draft == null || conflict),
              onPressed: draft == null || conflict ? null : _publish,
              child: Text(t.publish),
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
                    if (draft != null) _SyncStatus(draft: draft, onLoadTheirs: _loadTheirs),
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 24),
                    _CoverPhoto(
                      url: _coverUrl,
                      has: _coverId?.isNotEmpty ?? false,
                      busy: _coverBusy,
                      onChoose: _chooseCover,
                      onRemove: _removeCover,
                    ),
                    const SizedBox(height: 24),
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
                    field(
                      _ingredients,
                      t.ingredients,
                      minLines: 6,
                      hint: t.editorIngredientsHint,
                      onChanged: (_) {
                        setState(() {});
                        _changed();
                      },
                    ),
                    const SizedBox(height: 16),
                    IngredientLinksEditor(
                      lines: ingredientLineKeys(_ingredients.text),
                      picks: _ingredientLinks,
                      base: draft?.base,
                      direction: contentDirection,
                      onPick: (line) =>
                          unawaited(_pickIngredient(line, draft?.base, contentDirection)),
                    ),
                    const SizedBox(height: 24),
                    field(
                      _steps,
                      t.steps,
                      minLines: 6,
                      hint: t.editorStepsHint,
                      onChanged: (_) => _stepsChanged(),
                    ),
                    const SizedBox(height: 16),
                    StepMediaEditor(
                      steps: stepEntries(_steps.text),
                      media: _stepMedia,
                      busyKey: _stepBusy,
                      busyVideo: _stepBusyVideo,
                      direction: contentDirection,
                      onPhoto: _stepPhoto,
                      onVideo: _stepVideo,
                      onRemove: _removeStepMedia,
                    ),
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
                    ShadButton(
                      onPressed: () => ref.read(draftActionsProvider).keepMine(draft.localId),
                      child: Text(t.keepMine),
                    ),
                    ShadButton.outline(onPressed: onLoadTheirs, child: Text(t.loadTheirs)),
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

/// The recipe photo in the editor: a 4:3 preview, the way the feed shows it, and its actions.
class _CoverPhoto extends StatelessWidget {
  const _CoverPhoto({
    required this.url,
    required this.has,
    required this.busy,
    required this.onChoose,
    required this.onRemove,
  });

  final String? url;
  final bool has;
  final bool busy;
  final VoidCallback onChoose;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = AppPalette.of(theme.brightness);
    final url = this.url;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(t.coverPhoto, style: theme.textTheme.labelLarge)),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: CropShape.photo.aspect,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.surface2,
                border: Border.all(color: p.line),
              ),
              child: has && url != null && url.isNotEmpty
                  ? RecipeImage(url, semanticLabel: t.coverAlt)
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: has
                            ? AppIcon(TablerIcon.photo, size: 32, semanticLabel: t.coverAlt)
                            : Text(
                                t.coverEmpty,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
                              ),
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ShadButton.outline(
              size: ShadButtonSize.sm,
              enabled: !busy,
              onPressed: busy ? null : onChoose,
              leading: busy ? const ButtonSpinner() : const AppIcon(TablerIcon.photo, size: 16),
              child: Flexible(
                child: Text(
                  busy ? t.photoUploading : (has ? t.coverChange : t.coverAdd),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (has)
              ShadButton.ghost(
                size: ShadButtonSize.sm,
                enabled: !busy,
                onPressed: busy ? null : onRemove,
                child: Flexible(child: Text(t.coverRemove, overflow: TextOverflow.ellipsis)),
              ),
          ],
        ),
      ],
    );
  }
}
