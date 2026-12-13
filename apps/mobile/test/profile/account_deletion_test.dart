import 'package:crispai/app/app.dart';
import 'package:crispai/app/router.dart';
import 'package:crispai/core/api.dart';
import 'package:crispai/core/local_db.dart';
import 'package:crispai/features/library/offline_library.dart';
import 'package:crispai/features/profile/account_deletion.dart';
import 'package:crispai_api/crispai_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Scrollable;

import '../fakes.dart';

/// Answers every request with [status] and records what was asked.
class _Server extends Interceptor {
  _Server(this.status);

  final int status;
  final requests = <String>[];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    requests.add('${options.method} ${options.path}');
    final response = Response<dynamic>(requestOptions: options, statusCode: status);
    if (status >= 400) {
      handler.reject(
        DioException.badResponse(statusCode: status, requestOptions: options, response: response),
      );
    } else {
      handler.resolve(response);
    }
  }
}

Future<(ProviderContainer, _Server)> _setUp(int status) async {
  final server = _Server(status);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))..interceptors.add(server);
  final container = ProviderContainer(
    overrides: [
      ...fakeOverrides(FakeRecipeRepository()),
      apiProvider.overrideWithValue(CrispaiApi(dio: dio)),
    ],
  );
  addTearDown(container.dispose);
  await container.read(tokenStoreProvider).write(access: 'a', refresh: 'r');

  final db = container.read(localDatabaseProvider);
  final now = DateTime(2026, 12, 11);
  for (final owner in ['me', 'other']) {
    final id = 'd-$owner';
    final draft = DraftsCompanion.insert(localId: id, ownerId: owner, form: '{}', updatedAt: now);
    await db.into(db.drafts).insert(draft);
    final op = SyncOpsCompanion.insert(draftId: id, kind: SyncKind.save, createdAt: now);
    await db.into(db.syncOps).insert(op);
    final progress = CookingProgressEntriesCompanion.insert(
      ownerId: owner,
      recipeId: 'r1',
      progress: '{}',
      updatedAt: now,
    );
    await db.into(db.cookingProgressEntries).insert(progress);
    await container.read(offlineLibraryProvider).keep(owner, sampleRecipe);
  }
  return (container, server);
}

Future<List<String>> _owners(ProviderContainer container) async {
  final db = container.read(localDatabaseProvider);
  final drafts = await db.select(db.drafts).get();
  final ops = await db.select(db.syncOps).get();
  final progress = await db.select(db.cookingProgressEntries).get();
  final library = container.read(offlineLibraryProvider);
  return [
    ...drafts.map((d) => 'draft:${d.ownerId}'),
    ...ops.map((o) => 'op:${o.draftId}'),
    ...progress.map((p) => 'progress:${p.ownerId}'),
    for (final owner in ['me', 'other'])
      if ((await library.all(owner)).isNotEmpty) 'offline:$owner',
  ];
}

void main() {
  test('deleting the account clears only this account from the device', () async {
    final (container, server) = await _setUp(204);

    await container.read(accountDeletionProvider).deleteMine('me');

    expect(server.requests, ['DELETE /v1/me']);
    expect(await container.read(tokenStoreProvider).read(), isNull);
    expect(await _owners(container), [
      'draft:other',
      'op:d-other',
      'progress:other',
      'offline:other',
    ]);
  });

  test('a failed deletion leaves the person signed in with their data', () async {
    final (container, server) = await _setUp(500);

    await expectLater(container.read(accountDeletionProvider).deleteMine('me'), throwsA(anything));

    expect(server.requests, ['DELETE /v1/me']);
    expect(await container.read(tokenStoreProvider).read(), isNotNull);
    expect(await _owners(container), hasLength(8));
  });
  testWidgets('settings asks before deleting the account', (tester) async {
    final server = _Server(204);
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))..interceptors.add(server);
    final container = ProviderContainer(
      overrides: [
        ...fakeOverrides(FakeRecipeRepository(), viewer: sampleViewer),
        apiProvider.overrideWithValue(CrispaiApi(dio: dio)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const CrispApp()),
    );
    container.read(routerProvider).go('/profile');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('הגדרות חשבון'));
    await tester.pumpAndSettle();
    // The account actions are at the bottom of settings, below the fold on a phone.
    await tester.scrollUntilVisible(
      find.text('מחיקת החשבון'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('מחיקת החשבון'));
    await tester.pumpAndSettle();
    expect(find.textContaining('אי אפשר לבטל את זה'), findsOneWidget);

    await tester.tap(find.text('ביטול'));
    await tester.pumpAndSettle();
    expect(find.textContaining('אי אפשר לבטל את זה'), findsNothing);
    expect(server.requests, isEmpty);
  });
}
