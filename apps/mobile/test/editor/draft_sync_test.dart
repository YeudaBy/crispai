import 'package:crispai/core/local_db.dart';
import 'package:crispai/features/editor/draft.dart';
import 'package:crispai/features/editor/draft_actions.dart';
import 'package:crispai/features/editor/draft_store.dart';
import 'package:crispai/features/editor/draft_sync.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_remote.dart';

const owner = 'u1';

const shakshuka = DraftForm(
  title: 'שקשוקה',
  ingredients: '2 כפות שמן זית\n6 ביצים',
  steps: 'מחממים שמן ומבשלים 10 דקות.\nשוברים פנימה את הביצים.',
);

void main() {
  late LocalDatabase db;
  late DraftStore store;
  late FakeRecipeRemote remote;
  late DraftSync sync;
  late DraftActions actions;

  setUp(() {
    db = LocalDatabase(NativeDatabase.memory());
    store = DraftStore(db);
    remote = FakeRecipeRemote();
    sync = DraftSync(store, remote, debounce: const Duration(days: 1));
    actions = DraftActions(store, sync, remote);
  });

  tearDown(() async {
    sync.dispose();
    await db.close();
  });

  test('a draft written offline is created on the server once the network is back', () async {
    remote.offline = true;
    final draft = await actions.create(owner);
    await actions.edit(draft.localId, shakshuka);
    await actions.edit(draft.localId, shakshuka.copyWith(tips: 'עם לחם'));
    await sync.run();

    var local = (await store.get(draft.localId))!;
    expect(local.state, SyncState.pending);
    expect(local.serverId, isNull);
    final ops = await store.pendingOps();
    expect(ops, hasLength(1), reason: 'edits coalesce into one queued save');
    expect(ops.single.attempts, 1);

    remote.offline = false;
    await sync.run();
    local = (await store.get(draft.localId))!;
    expect(remote.calls, ['create']);
    expect(local.serverId, 'r1');
    expect(local.state, SyncState.synced);
    expect(remote.bodies.single['tips'], 'עם לחם');
    expect(await store.pendingOps(), isEmpty);
    // Timer detection ran for the new step text.
    final steps = ((remote.bodies.single['step_sections']! as List).single as Map)['steps'] as List;
    expect((steps.first as Map)['timers'], [
      {'label': null, 'duration_seconds': 600},
    ]);
  });

  test('later saves send the base version and keep line ids', () async {
    final draft = await actions.create(owner);
    await actions.edit(draft.localId, shakshuka);
    await sync.run();
    await actions.edit(draft.localId, shakshuka.copyWith(steps: '${shakshuka.steps}\nמגישים.'));
    await sync.run();

    expect(remote.calls, ['create', 'replace r1@1']);
    final body = remote.bodies.last;
    final items = ((body['ingredient_sections']! as List).single as Map)['items'] as List;
    expect(items.map((i) => (i as Map)['id']), everyElement(isNot(startsWith('tmp_'))));
    expect((await store.get(draft.localId))!.base!.version, 2);
  });

  test('an edit made while a save is in flight is sent next', () async {
    final draft = await actions.create(owner);
    remote.duringWrite = () async {
      remote.duringWrite = null;
      await store.edit(draft.localId, shakshuka.copyWith(title: 'שקשוקה ירוקה'));
    };
    await actions.edit(draft.localId, shakshuka);
    await sync.run();

    expect(remote.calls, ['create', 'replace r1@1']);
    expect(remote.recipes['r1']!.form.title, 'שקשוקה ירוקה');
    expect((await store.get(draft.localId))!.state, SyncState.synced);
  });

  test('a conflict waits for the user: keep mine overwrites the server copy', () async {
    final draft = await actions.create(owner);
    await actions.edit(draft.localId, shakshuka);
    await sync.run();
    remote.editElsewhere('r1', 'שקשוקה מהמחשב');
    await actions.edit(draft.localId, shakshuka.copyWith(title: 'שקשוקה מהטלפון'));
    await sync.run();

    var local = (await store.get(draft.localId))!;
    expect(local.state, SyncState.conflict);
    expect(local.conflictVersion, 2);
    expect(await store.pendingOps(), isEmpty);

    // More typing during the conflict stays local.
    await actions.edit(draft.localId, shakshuka.copyWith(title: 'שקשוקה מהטלפון!'));
    expect(await store.pendingOps(), isEmpty);

    await actions.keepMine(draft.localId);
    local = (await store.get(draft.localId))!;
    expect(remote.calls.last, 'replace r1@2');
    expect(local.state, SyncState.synced);
    expect(remote.recipes['r1']!.form.title, 'שקשוקה מהטלפון!');
  });

  test('a conflict resolved by loading the server copy drops local edits', () async {
    final draft = await actions.create(owner);
    await actions.edit(draft.localId, shakshuka);
    await sync.run();
    remote.editElsewhere('r1', 'שקשוקה מהמחשב');
    await actions.edit(draft.localId, shakshuka.copyWith(title: 'מקומי'));
    await sync.run();

    final form = await actions.loadTheirs(draft.localId);
    final local = (await store.get(draft.localId))!;
    expect(form!.title, 'שקשוקה מהמחשב');
    expect(local.form.title, 'שקשוקה מהמחשב');
    expect(local.base!.version, 2);
    expect(local.state, SyncState.synced);
  });

  test('publishing sends pending edits first and then removes the local copy', () async {
    final draft = await actions.create(owner);
    await actions.edit(draft.localId, shakshuka);
    await actions.publish(draft.localId);

    expect(remote.calls, ['create', 'publish r1@1']);
    expect(remote.recipes['r1']!.base.published, isTrue);
    expect(await store.get(draft.localId), isNull);
  });

  test('publishing offline waits in the queue', () async {
    final draft = await actions.create(owner);
    await actions.edit(draft.localId, shakshuka);
    remote.offline = true;
    await actions.publish(draft.localId);
    var local = (await store.get(draft.localId))!;
    expect(local.publishRequested, isTrue);
    expect(local.state, SyncState.pending);

    remote.offline = false;
    await sync.run();
    expect(await store.get(draft.localId), isNull);
  });

  test('a recipe without steps is not ready to publish', () async {
    final draft = await actions.create(owner);
    await actions.edit(draft.localId, const DraftForm(title: 'רק שם', ingredients: 'מלח'));
    await actions.publish(draft.localId);

    final local = (await store.get(draft.localId))!;
    expect(local.state, SyncState.failed);
    expect(local.syncError, 'not_ready');
    expect(local.publishRequested, isFalse);
    expect(await store.pendingOps(), isEmpty);
  });

  test('deleting a synced draft deletes it on the server too', () async {
    final draft = await actions.create(owner);
    await actions.edit(draft.localId, shakshuka);
    await sync.run();
    await actions.delete(draft.localId);
    await sync.run();

    expect(remote.calls.last, 'delete r1');
    expect(remote.recipes, isEmpty);
    expect(await store.watchAll(owner).first, isEmpty);
  });

  test('a draft deleted while its create is in flight is removed from the server', () async {
    final draft = await actions.create(owner);
    remote.duringWrite = () => store.delete(draft.localId);
    await sync.run();

    expect(remote.calls, ['create', 'delete r1']);
    expect(remote.recipes, isEmpty);
    expect(await store.pendingOps(), isEmpty);
  });

  test('editing a server recipe reuses its local draft', () async {
    final draft = await actions.create(owner);
    await actions.edit(draft.localId, shakshuka);
    await sync.run();

    final again = await actions.openServerRecipe(owner, 'r1');
    expect(again.localId, draft.localId);
    expect(remote.calls.last, 'fetch r1'); // refreshed: it had no unsent edits

    remote.offline = true;
    await store.edit(draft.localId, shakshuka.copyWith(title: 'עריכה בלי רשת'));
    final offline = await actions.openServerRecipe(owner, 'r1');
    expect(offline.form.title, 'עריכה בלי רשת');
  });

  test('drafts are listed per user, newest first', () async {
    final a = await actions.create(owner);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final b = await actions.create(owner);
    await actions.create('someone-else');
    final listed = await store.watchAll(owner).first;
    expect(listed.map((d) => d.localId), [b.localId, a.localId]);
  });
}
