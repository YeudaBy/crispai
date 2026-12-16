import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../app/user_avatar.dart';
import '../../app/app_icon.dart';
import '../../app/drawing.dart';
import '../../app/empty_state.dart';
import '../../app/controls.dart';
import '../../app/palette.dart';
import '../../app/steam_loader.dart';
import '../../app/toasts.dart';
import '../../core/image_files.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../recipes/domain.dart';
import '../recipes/recipe_repository.dart';
import 'cooked_composer.dart';
import 'report_sheet.dart';
import 'reactions.dart';
import 'social_repository.dart';

/// Comments and "I cooked this" posts of one recipe, in two tabs.
class CommentsScreen extends ConsumerWidget {
  const CommentsScreen({super.key, required this.recipeId, this.cookedTab = false});

  final String recipeId;
  final bool cookedTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      initialIndex: cookedTab ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.comments),
          bottom: TabBar(
            tabs: [
              Tab(text: t.comments),
              Tab(text: t.cookedThis),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _CommentsTab(recipeId: recipeId),
            _CookedTab(recipeId: recipeId),
          ],
        ),
      ),
    );
  }
}

/// Who wrote the recipe, so its author can pin a comment. Null when it can't be read.
final _recipeAuthorProvider = FutureProvider.autoDispose.family<String?, String>((ref, id) async {
  try {
    return (await ref.watch(recipeRepositoryProvider).recipe(id)).author.id;
  } catch (_) {
    return null;
  }
});

/// The direction of user-written text, guessed from its first strong character.
TextDirection textDirectionOf(String text) =>
    Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;

String _when(DateTime time) => DateFormat.yMd('he').add_Hm().format(time.toLocal());

/// Author line: a link to their profile, plus small badges.
class _Byline extends StatelessWidget {
  const _Byline({required this.author, required this.time, this.badges = const []});
  final Author author;
  final DateTime time;
  final List<String> badges;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        InkWell(
          onTap: () => context.push('/u/${author.handle}'),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                UserAvatar(
                  name: author.displayName,
                  url: author.avatarUrl,
                  defaultAvatar: author.defaultAvatar,
                  size: 28,
                ),
                const SizedBox(width: 8),
                Text(
                  author.displayName,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
        for (final badge in badges)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              badge,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        Text(
          _when(time),
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _CommentsTab extends ConsumerStatefulWidget {
  const _CommentsTab({required this.recipeId});
  final String recipeId;

  @override
  ConsumerState<_CommentsTab> createState() => _CommentsTabState();
}

class _CommentsTabState extends ConsumerState<_CommentsTab> {
  final _items = <Comment>[];
  String? _cursor;
  bool _loading = false;
  bool _done = false;
  bool _failed = false;
  Comment? _replyTo;
  bool _sending = false;
  final _text = TextEditingController();
  final _focus = FocusNode();

  /// The comment being edited in place, and its text.
  String? _editing;
  final _edit = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _more();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _edit.dispose();
    super.dispose();
  }

  Future<void> _more({bool reset = false}) async {
    if (_loading || (_done && !reset)) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await ref
          .read(socialRepositoryProvider)
          .comments(widget.recipeId, cursor: reset ? null : _cursor);
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(page.items);
        _cursor = page.nextCursor;
        _done = page.nextCursor == null;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final body = _text.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(socialRepositoryProvider)
          .addComment(widget.recipeId, body, parentId: _replyTo?.id);
      _text.clear();
      setState(() => _replyTo = null);
      await _more(reset: true);
    } catch (_) {
      if (mounted) {
        AppToaster.of(context).error(AppLocalizations.of(context).errorGeneric);
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _delete(Comment comment) async {
    final t = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      message: t.deleteCommentConfirm,
      confirm: t.delete,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(socialRepositoryProvider).deleteComment(comment.id);
      await _more(reset: true);
    } catch (_) {
      if (mounted) {
        AppToaster.of(context).error(t.errorGeneric);
      }
    }
  }

  void _startEdit(Comment c) => setState(() {
    _editing = c.id;
    _edit.text = c.body;
  });

  Future<void> _saveEdit(Comment c) async {
    final body = _edit.text.trim();
    if (body.isEmpty || _saving) return;
    if (body == c.body) return setState(() => _editing = null);
    setState(() => _saving = true);
    try {
      final saved = await ref.read(socialRepositoryProvider).editComment(c.id, body);
      if (mounted) {
        setState(() {
          _replace(saved);
          _editing = null;
        });
      }
    } catch (_) {
      if (mounted) AppToaster.of(context).error(AppLocalizations.of(context).errorGeneric);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _togglePin(Comment c) async {
    try {
      await ref.read(socialRepositoryProvider).setPinned(c.id, !c.pinned);
      // Pinning moves the comment to the top and unpins any other, so read the list again.
      await _more(reset: true);
    } catch (_) {
      if (mounted) AppToaster.of(context).error(AppLocalizations.of(context).errorGeneric);
    }
  }

  /// Puts [changed] in place of the comment with its id, at the top level or as a reply.
  void _replace(Comment changed) {
    for (var i = 0; i < _items.length; i++) {
      final c = _items[i];
      if (c.id == changed.id) {
        _items[i] = changed.copyWith(replies: c.replies);
        return;
      }
      final r = c.replies.indexWhere((r) => r.id == changed.id);
      if (r >= 0) {
        _items[i] = c.copyWith(replies: [...c.replies]..[r] = changed);
        return;
      }
    }
  }

  Widget _comment(Comment c, {bool reply = false}) {
    final t = AppLocalizations.of(context);
    final viewer = ref.read(sessionProvider).value;
    final signedIn = viewer != null;
    final isRecipeAuthor =
        signedIn && ref.read(_recipeAuthorProvider(widget.recipeId)).value == viewer.id;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(reply ? 40 : 16, 4, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Byline(
            author: c.author,
            time: c.createdAt,
            badges: [
              if (c.byRecipeAuthor) t.recipeAuthorBadge,
              if (c.pinned) t.pinned,
              if (c.edited) t.edited,
            ],
          ),
          if (_editing == c.id)
            _EditBox(
              controller: _edit,
              busy: _saving,
              onSave: () => _saveEdit(c),
              onCancel: () => setState(() => _editing = null),
            )
          else
            Text(c.body, textDirection: textDirectionOf(c.body)),
          const SizedBox(height: 4),
          ReactionsBar(target: ReactionTarget.comment, id: c.id, initial: c.reactions),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!reply && signedIn)
                ShadButton.ghost(
                  size: ShadButtonSize.sm,
                  onPressed: () {
                    setState(() => _replyTo = c);
                    _focus.requestFocus();
                  },
                  child: Text(t.reply),
                ),
              if (c.canEdit && _editing != c.id)
                ShadButton.ghost(
                  size: ShadButtonSize.sm,
                  onPressed: () => _startEdit(c),
                  child: Text(t.editComment),
                ),
              if (!reply && isRecipeAuthor)
                ShadButton.ghost(
                  size: ShadButtonSize.sm,
                  onPressed: () => _togglePin(c),
                  child: Text(c.pinned ? t.unpinComment : t.pinComment),
                ),
              if (c.canDelete)
                IconButton(
                  tooltip: t.deleteComment,
                  onPressed: () => _delete(c),
                  icon: AppIcon(TablerIcon.trash, size: 20, semanticLabel: t.deleteComment),
                ),
              if (signedIn && viewer.id != c.author.id)
                ReportIconButton(target: ReportTarget.comment, id: c.id),
            ],
          ),
          for (final r in c.replies) _comment(r, reply: true),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final signedIn = ref.watch(sessionProvider).value != null;
    if (signedIn) ref.watch(_recipeAuthorProvider(widget.recipeId));
    return Column(
      children: [
        Expanded(
          child: _items.isEmpty && _done
              ? Center(
                  child: SingleChildScrollView(
                    child: EmptyState(
                      compact: true,
                      art: EmptyArt.comments,
                      title: t.noComments,
                      body: t.noCommentsBody,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    for (final c in _items) _comment(c),
                    if (_failed)
                      Center(
                        child: ShadButton.ghost(onPressed: _more, child: Text(t.retry)),
                      )
                    else if (_loading)
                      const Padding(padding: EdgeInsets.all(16), child: CenteredLoader())
                    else if (!_done)
                      Center(
                        child: ShadButton.ghost(onPressed: _more, child: Text(t.loadMore)),
                      ),
                  ],
                ),
        ),
        if (signedIn)
          _Composer(
            controller: _text,
            focusNode: _focus,
            hint: t.commentHint,
            busy: _sending,
            onSend: _send,
            replyingTo: _replyTo == null ? null : t.replyingTo(_replyTo!.author.displayName),
            onCancelReply: () => setState(() => _replyTo = null),
          )
        else
          _SignInRow(),
      ],
    );
  }
}

class _CookedTab extends ConsumerStatefulWidget {
  const _CookedTab({required this.recipeId});
  final String recipeId;

  @override
  ConsumerState<_CookedTab> createState() => _CookedTabState();
}

class _CookedTabState extends ConsumerState<_CookedTab> {
  List<CookedPost>? _posts;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final page = await ref.read(socialRepositoryProvider).cooked(widget.recipeId);
      if (mounted) setState(() => _posts = page.items);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Opens "how did it turn out?" in a sheet. Stars are given on the recipe page, where the
  /// recipe is at hand; here the post carries photos and words.
  Future<void> _compose() async {
    final post = await showModalBottomSheet<CookedPost>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(sheet).bottom),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    AppLocalizations.of(sheet).rateTitle,
                    style: Theme.of(sheet).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 12),
                CookedComposer(
                  recipeId: widget.recipeId,
                  onPosted: (post) => Navigator.of(sheet).pop(post),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (post != null && mounted) setState(() => _posts = [post, ...?_posts]);
  }

  Future<void> _delete(CookedPost post) async {
    final t = AppLocalizations.of(context);
    final toaster = AppToaster.of(context);
    final sure = await confirmAction(
      context,
      message: t.deleteCookedConfirm,
      confirm: t.delete,
      destructive: true,
    );
    if (!sure) return;
    try {
      await ref.read(socialRepositoryProvider).deleteCooked(post.id);
      if (mounted) setState(() => _posts = [...?_posts]..removeWhere((p) => p.id == post.id));
    } catch (_) {
      toaster.error(t.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final viewer = ref.watch(sessionProvider).value;
    final signedIn = viewer != null;
    final posts = _posts;
    return Column(
      children: [
        Expanded(
          child: posts == null
              ? Center(
                  child: _failed
                      ? ShadButton.ghost(onPressed: _load, child: Text(t.retry))
                      : const SteamLoader(),
                )
              : posts.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(t.noCooked, textAlign: TextAlign.center),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: posts.length,
                  separatorBuilder: (_, _) => const Divider(height: 24),
                  itemBuilder: (context, i) {
                    final p = posts[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _Byline(author: p.user, time: p.createdAt),
                            ),
                            if (signedIn && viewer.id == p.user.id)
                              IconButton(
                                tooltip: t.deleteCooked,
                                onPressed: () => _delete(p),
                                icon: AppIcon(
                                  TablerIcon.trash,
                                  size: 20,
                                  semanticLabel: t.deleteCooked,
                                ),
                              )
                            else if (signedIn)
                              ReportIconButton(target: ReportTarget.cookedPost, id: p.id),
                          ],
                        ),
                        if (p.stars != null) ...[
                          const SizedBox(height: 4),
                          _PostStars(stars: p.stars!),
                        ],
                        if (p.photoUrls.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _PostPhotos(urls: p.photoUrls),
                        ],
                        if (p.note != null) ...[
                          const SizedBox(height: 8),
                          Text(p.note!, textDirection: textDirectionOf(p.note!)),
                        ],
                        const SizedBox(height: 6),
                        ReactionsBar(
                          target: ReactionTarget.cookedPost,
                          id: p.id,
                          initial: p.reactions,
                        ),
                      ],
                    );
                  },
                ),
        ),
        if (signedIn)
          Material(
            color: AppPalette.of(Theme.of(context).brightness).bg,
            shape: Border(top: BorderSide(color: AppPalette.of(Theme.of(context).brightness).line)),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: ShadButton(
                  width: double.infinity,
                  height: 48,
                  onPressed: _compose,
                  leading: const AppIcon(TablerIcon.chefHat, size: 20, color: Colors.white),
                  child: Text(t.cookedOpenComposer),
                ),
              ),
            ),
          )
        else
          _SignInRow(),
      ],
    );
  }
}

/// The stars someone gave with their post.
class _PostStars extends StatelessWidget {
  const _PostStars({required this.stars});
  final int stars;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: AppLocalizations.of(context).cookedStars(stars),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < stars; i++) AppIcon(TablerIcon.starFilled, size: 16, color: color),
        ],
      ),
    );
  }
}

/// A post's photos: one fills the frame; two sit side by side; three or four make a grid.
class _PostPhotos extends StatelessWidget {
  const _PostPhotos({required this.urls});
  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    Widget photo(String url) => RecipeImage(url, semanticLabel: '');
    const gap = SizedBox(width: 2, height: 2);
    final child = switch (urls.length) {
      1 => photo(urls[0]),
      2 => Row(
        children: [
          Expanded(child: photo(urls[0])),
          gap,
          Expanded(child: photo(urls[1])),
        ],
      ),
      3 => Row(
        children: [
          Expanded(child: photo(urls[0])),
          gap,
          Expanded(
            child: Column(
              children: [
                Expanded(child: photo(urls[1])),
                gap,
                Expanded(child: photo(urls[2])),
              ],
            ),
          ),
        ],
      ),
      _ => Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(child: photo(urls[0])),
                gap,
                Expanded(child: photo(urls[1])),
              ],
            ),
          ),
          gap,
          Expanded(
            child: Row(
              children: [
                Expanded(child: photo(urls[2])),
                gap,
                Expanded(child: photo(urls[3])),
              ],
            ),
          ),
        ],
      ),
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(aspectRatio: urls.length == 1 ? 4 / 3 : 1, child: child),
    );
  }
}

/// A comment's text, open for editing where it stands, with save and cancel.
class _EditBox extends StatelessWidget {
  const _EditBox({
    required this.controller,
    required this.busy,
    required this.onSave,
    required this.onCancel,
  });

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          autofocus: true,
          minLines: 1,
          maxLines: 6,
          maxLength: 2000,
          decoration: InputDecoration(labelText: t.editCommentLabel),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ShadButton.ghost(size: ShadButtonSize.sm, onPressed: onCancel, child: Text(t.cancel)),
            ListenableBuilder(
              listenable: controller,
              builder: (_, _) => ShadButton(
                size: ShadButtonSize.sm,
                enabled: !busy && controller.text.trim().isNotEmpty,
                onPressed: onSave,
                leading: busy ? const ButtonSpinner() : null,
                child: Text(t.save),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.hint,
    required this.busy,
    required this.onSend,
    this.focusNode,
    this.replyingTo,
    this.onCancelReply,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final bool busy;
  final VoidCallback onSend;
  final String? replyingTo;
  final VoidCallback? onCancelReply;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = AppPalette.of(Theme.of(context).brightness);
    // A hairline over the composer, like the app bar's, rather than a shadow.
    return Material(
      color: p.bg,
      shape: Border(top: BorderSide(color: p.line)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (replyingTo != null)
                Row(
                  children: [
                    Expanded(child: Text(replyingTo!)),
                    IconButton(
                      tooltip: t.cancel,
                      onPressed: onCancelReply,
                      icon: AppIcon(TablerIcon.close, size: 20, semanticLabel: t.cancel),
                    ),
                  ],
                ),
              Row(
                children: [
                  Expanded(
                    child: ValueListenableBuilder(
                      valueListenable: controller,
                      builder: (context, value, _) => TextField(
                        controller: controller,
                        focusNode: focusNode,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 2000,
                        textDirection: value.text.isEmpty ? null : textDirectionOf(value.text),
                        decoration: InputDecoration(hintText: hint, counterText: ''),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ValueListenableBuilder(
                    valueListenable: controller,
                    builder: (context, value, _) => ShadButton(
                      enabled: !(busy || value.text.trim().isEmpty),
                      onPressed: busy || value.text.trim().isEmpty ? null : onSend,
                      child: Text(t.send),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignInRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(child: Text(t.signInToAct)),
            ShadButton.ghost(onPressed: () => context.push('/login'), child: Text(t.signIn)),
          ],
        ),
      ),
    );
  }
}
