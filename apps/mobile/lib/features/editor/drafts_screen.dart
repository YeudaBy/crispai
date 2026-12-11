import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../app/drawing.dart';
import '../../app/empty_state.dart';
import '../../app/app_icon.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/session.dart';
import '../saved/saved_screen.dart';
import 'draft.dart';
import 'draft_actions.dart';
import 'draft_store.dart';
import 'editor_screen.dart';

final _draftsProvider = StreamProvider.autoDispose.family<List<Draft>, String>(
  (ref, ownerId) => ref.watch(draftStoreProvider).watchAll(ownerId),
);

/// The drafts on this device, newest first. Works offline.
class DraftsScreen extends ConsumerWidget {
  const DraftsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final viewer = ref.watch(sessionProvider).value;
    if (viewer == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.drafts)),
        body: SignedOutPrompt(message: t.profileSignedOut),
      );
    }
    final drafts = ref.watch(_draftsProvider(viewer.id)).value ?? const <Draft>[];
    return Scaffold(
      appBar: AppBar(title: Text(t.drafts)),
      floatingActionButton: NewRecipeButton(ownerId: viewer.id),
      body: drafts.isEmpty
          ? Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  art: EmptyArt.recipes,
                  title: t.draftsEmptyTitle,
                  body: t.draftsEmpty,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: drafts.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) => _DraftTile(draft: drafts[i]),
            ),
    );
  }
}

class _DraftTile extends StatelessWidget {
  const _DraftTile({required this.draft});
  final Draft draft;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final title = draft.form.title.trim();
    final status = switch (draft.state) {
      SyncState.synced => draft.published ? t.published : t.syncSynced,
      SyncState.pending => t.syncPending,
      SyncState.conflict => t.syncConflict,
      SyncState.failed => syncErrorText(t, draft.syncError),
    };
    final edited = DateFormat.yMd('he').add_Hm().format(draft.updatedAt);
    return ListTile(
      minTileHeight: 64,
      leading: AppIcon(draft.state == SyncState.pending ? TablerIcon.offline : TablerIcon.notes),
      title: Text(
        title.isEmpty ? t.draftUntitled : title,
        textDirection: title.isEmpty
            ? null
            : (draft.form.isRtl ? TextDirection.rtl : TextDirection.ltr),
      ),
      subtitle: Text('$status · $edited'),
      onTap: () => context.push('/drafts/${draft.localId}'),
    );
  }
}

/// Starts a new draft on the device and opens it.
class NewRecipeButton extends ConsumerWidget {
  const NewRecipeButton({super.key, required this.ownerId});
  final String ownerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return FloatingActionButton.extended(
      heroTag: 'new-recipe',
      onPressed: () async {
        final draft = await ref.read(draftActionsProvider).create(ownerId);
        if (context.mounted) await context.push('/drafts/${draft.localId}');
      },
      icon: const AppIcon(TablerIcon.plus),
      label: Text(t.newRecipe),
    );
  }
}
