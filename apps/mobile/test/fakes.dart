import 'package:crispai/features/auth/welcome_screen.dart';
import 'package:crispai/features/settings/units.dart';

import 'dart:async';

import 'package:crispai/app/appearance.dart';
import 'package:crispai/core/api.dart';

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';

import 'package:crispai/core/clock_timers.dart';
import 'package:crispai/core/image_cache.dart';
import 'package:crispai/core/image_files.dart';
import 'package:crispai/core/local_db.dart';
import 'package:crispai/core/snapshot_store.dart';
import 'package:crispai/core/timer_notifications.dart';
import 'package:crispai/core/token_store.dart';
import 'package:crispai/core/web_links.dart';
import 'package:crispai/features/cooking/cook_text_size.dart';
import 'package:crispai/features/activity/activity_repository.dart';
import 'package:crispai/features/collections/collections_repository.dart';
import 'package:crispai/features/auth/recovery.dart';
import 'package:crispai/features/auth/google_auth.dart';
import 'package:crispai/features/auth/session.dart';
import 'package:crispai/features/book/book_repository.dart';
import 'package:crispai/features/book/book_store.dart';
import 'package:crispai/features/book/share_inbox.dart';
import 'package:crispai/features/cooking/cooking_progress.dart';
import 'package:crispai/features/editor/my_recipes.dart';
import 'package:crispai/features/editor/recipe_remote.dart';
import 'package:crispai/features/notifications/notifications_repository.dart';
import 'package:crispai/features/notifications/push.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:crispai/features/shopping/shopping_repository.dart';
import 'package:crispai/features/recipes/recipe_repository.dart';
import 'package:crispai/features/search/search_filters.dart';
import 'package:crispai/features/social/reaction_model.dart';
import 'package:crispai/features/social/social_repository.dart';
import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:flutter_riverpod/misc.dart' show Override;

const _author = Author(id: 'u1', handle: 'noa_cooks', displayName: 'נועה כהן');

final sampleRecipe = RecipeDetail(
  id: 'r1',
  title: 'שקשוקה',
  language: 'he',
  author: _author,
  servings: 4,
  servingsUnit: 'servings',
  totalMinutes: 35,
  prepMinutes: 10,
  cookMinutes: 25,
  difficulty: Difficulty.easy,
  tips: 'אפשר להוסיף פטה בסוף.',
  ingredients: const [
    IngredientGroup(
      items: [
        Ingredient(id: 'i1', display: '2 כפות שמן זית'),
        Ingredient(id: 'i2', display: '6 ביצים'),
      ],
    ),
  ],
  steps: const [
    RecipeStep(
      id: 's1',
      number: 1,
      text: 'מחממים שמן ומבשלים 10 דקות.',
      timers: [TimerSpec(id: 't1', seconds: 600)],
      ingredientIds: ['i1'],
    ),
    RecipeStep(id: 's2', number: 2, text: 'שוברים פנימה את הביצים.', ingredientIds: ['i2']),
  ],
);

class FakeRecipeRepository implements RecipeRepository {
  int likeCalls = 0;
  final savedCalls = <(String, bool)>[];

  List<RecipeCardData> get sampleCards => _page.items;

  Paged<RecipeCardData> get _page => Paged([
    for (var i = 0; i < 3; i++)
      RecipeCardData(id: 'r$i', title: 'מתכון $i', author: _author, totalMinutes: 20 + i),
  ], null);

  /// A site with no published recipes yet.
  bool empty = false;
  final feeds = <Feed>[];

  @override
  Future<Paged<RecipeCardData>> feed(Feed feed, {String? cursor}) async {
    feeds.add(feed);
    return empty ? const Paged([], null) : _page;
  }

  @override
  Future<Paged<RecipeCardData>> search(
    String query, {
    SearchFilters filters = const SearchFilters(),
    String? cursor,
  }) async {
    lastQuery = query;
    lastFilters = filters;
    return _page;
  }

  String? lastQuery;
  SearchFilters? lastFilters;

  @override
  Future<Paged<PantryMatch>> byIngredients(List<String> have, {String? cursor}) async => Paged([
    PantryMatch(recipe: _page.items.first, matched: have.take(1).toList(), missing: 2, total: 4),
  ], null);

  @override
  Future<Taxonomy> taxonomy() async => (
    categories: const [TaxonomyOption('soup', 'מרקים'), TaxonomyOption('breakfast', 'ארוחת בוקר')],
    diets: const [TaxonomyOption('vegan', 'טבעוני')],
    cuisines: const [TaxonomyOption('italian', 'איטלקי')],
  );
  @override
  Future<Paged<RecipeCardData>> saved({String? cursor}) async => _page;

  /// What a profile lists, when a test sets it; the sample cards otherwise.
  List<RecipeCardData>? authored;

  @override
  Future<Paged<RecipeCardData>> byAuthor(String handle, {String? cursor}) async =>
      authored == null ? _page : Paged(authored!, null);
  @override
  Future<RecipeDetail> recipe(String id, {double? servings}) async {
    if (gone.contains(id)) throw StateError('not found');
    return others[id] ?? detail;
  }

  /// What [recipe] returns.
  RecipeDetail detail = sampleRecipe;

  /// Other recipes by id (the original of a fork), and ids that are no longer there.
  final others = <String, RecipeDetail>{};
  final gone = <String>{};

  /// Recipes forked, and the id each copy gets.
  final forked = <String>[];
  String forkId = 'copy1';

  @override
  Future<String> fork(String id) async {
    forked.add(id);
    return forkId;
  }

  @override
  Future<({bool liked, int likes})> setLiked(String id, bool liked) async {
    likeCalls++;
    return (liked: liked, likes: liked ? 1 : 0);
  }

  @override
  Future<({bool saved, int saves})> setSaved(String id, bool saved) async {
    savedCalls.add((id, saved));
    return (saved: saved, saves: saved ? 1 : 0);
  }
}

class FakeWebLinks extends WebLinks {
  /// Website paths and outside addresses that were opened.
  final opened = <String>[];
  final shared = <String>[];
  bool accept = true;

  @override
  Future<bool> open(String path) async {
    opened.add(path);
    return accept;
  }

  @override
  Future<bool> openUrl(String url) async {
    opened.add(url);
    return accept;
  }

  @override
  Future<bool> share(String text) async {
    shared.add(text);
    return accept;
  }
}

class FakeClockTimers implements ClockTimers {
  final started = <(Duration, String)>[];
  bool accept = true;

  @override
  Future<bool> start(Duration duration, String label) async {
    started.add((duration, label));
    return accept;
  }
}

const sampleViewer = Viewer(
  id: 'u1',
  handle: 'noa_cooks',
  displayName: 'נועה כהן',
  emailVerified: true,
  defaultAvatar: 'whisk',
);

/// A session that is already signed in as [viewer].
class FakeSession extends SessionController {
  FakeSession(this.viewer);
  final Viewer? viewer;

  @override
  Future<Viewer?> build() async => viewer;
}

List<Override> fakeOverrides(
  FakeRecipeRepository repo, {
  ClockTimers? clock,
  Viewer? viewer,
  LocalDatabase? db,
  RecipeRemote? remote,
  SocialRepository? social,
  CookingSessionRemote? cooking,
  GoogleAuth? google,
  WebLinks? links,
  ActivityRepository? activity,
  SnapshotStore? snapshots,
  CookTextStore? cookText,
  FakeTimerNotifications? notifications,
  ShareSource? shares,
  PushSource? push,
  NotificationsRepository? inbox,
  ShoppingRepository? shopping,
  MyRecipesRepository? mine,
  AuthRecovery? recovery,
  CollectionsRepository? collections,
  UnitsRepository? units,
  WelcomeRepository? welcome,
}) {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  // Never let tests open the on-disk database (sign-in sync, cooking progress…).
  final database = db ?? LocalDatabase(NativeDatabase.memory());
  return [
    clockTimersProvider.overrideWithValue(clock ?? FakeClockTimers()),
    // The book sits in front of the fake, as in the app, so book recipes open in tests too.
    recipeRepositoryProvider.overrideWith(
      (ref) => BookFirstRecipeRepository(repo, ref.watch(bookStoreProvider)),
    ),
    bookPhotosProvider.overrideWithValue(FakeBookPhotos()),
    timerNotificationsProvider.overrideWithValue(notifications ?? FakeTimerNotifications()),
    timerPicturesProvider.overrideWithValue(FakeTimerPictures()),
    apiRecipeRepositoryProvider.overrideWithValue(repo),
    imageFilesProvider.overrideWithValue(FakeImageFiles()),
    networkImageCacheProvider.overrideWithValue(const PlainNetworkImageCache()),
    snapshotStoreProvider.overrideWithValue(snapshots ?? MemorySnapshotStore()),
    tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
    if (viewer != null) sessionProvider.overrideWith(() => FakeSession(viewer)),
    localDatabaseProvider.overrideWithValue(database),
    cookingSessionRemoteProvider.overrideWithValue(cooking ?? FakeCookingSessionRemote()),
    if (remote != null) recipeRemoteProvider.overrideWithValue(remote),
    socialRepositoryProvider.overrideWithValue(social ?? FakeSocialRepository()),
    googleAuthProvider.overrideWithValue(google ?? FakeGoogleAuth()),
    webLinksProvider.overrideWithValue(links ?? FakeWebLinks()),
    appearanceStoreProvider.overrideWithValue(MemoryAppearanceStore()),
    cookTextStoreProvider.overrideWithValue(cookText ?? MemoryCookTextStore()),
    activityRepositoryProvider.overrideWithValue(activity ?? FakeActivityRepository()),
    shareSourceProvider.overrideWithValue(shares ?? FakeShareSource()),
    pushSourceProvider.overrideWithValue(push ?? FakePushSource(available: false)),
    pushPreferenceStoreProvider.overrideWithValue(MemoryPushPreferenceStore()),
    notificationsRepositoryProvider.overrideWithValue(inbox ?? FakeNotificationsRepository()),
    shoppingRepositoryProvider.overrideWithValue(shopping ?? FakeShoppingRepository()),
    myRecipesRepositoryProvider.overrideWithValue(mine ?? FakeMyRecipesRepository()),
    authRecoveryProvider.overrideWithValue(recovery ?? FakeAuthRecovery()),
    collectionsRepositoryProvider.overrideWithValue(collections ?? FakeCollectionsRepository()),
    unitsRepositoryProvider.overrideWithValue(units ?? FakeUnitsRepository()),
    welcomeRepositoryProvider.overrideWithValue(welcome ?? FakeWelcomeRepository()),
  ];
}

/// Firebase on the phone: [deliver] and [tap] act as a push arriving while the app is open or
/// being tapped in the notification shade.
class FakePushSource implements PushSource {
  FakePushSource({this.available = true, this.allowed = true, this.startedBy});

  final bool available;
  bool allowed;
  String currentToken = 'fcm-token-1';
  PushMessage? startedBy;
  int permissionAsks = 0;
  final _refresh = StreamController<String>.broadcast();
  final _foreground = StreamController<PushMessage>.broadcast();
  final _opened = StreamController<PushMessage>.broadcast();

  void refreshToken(String token) {
    currentToken = token;
    _refresh.add(token);
  }

  void deliver(PushMessage message) => _foreground.add(message);
  void tap(PushMessage message) => _opened.add(message);

  @override
  Future<bool> start() async => available;

  @override
  Future<bool> requestPermission() async {
    permissionAsks++;
    return allowed;
  }

  @override
  Future<String?> token() async => currentToken;

  @override
  Stream<String> get tokenRefresh => _refresh.stream;

  @override
  Stream<PushMessage> get foreground => _foreground.stream;

  @override
  Stream<PushMessage> get opened => _opened.stream;

  @override
  Future<PushMessage?> initial() async => startedBy;
}

class MemoryPushPreferenceStore implements PushPreferenceStore {
  MemoryPushPreferenceStore([this.on = true]);
  bool on;

  @override
  Future<bool> load() async => on;

  @override
  Future<void> save(bool on) async => this.on = on;
}

/// Android's share sheet: [send] hands the app an item, as when someone shares to Crispai.

/// Android's share sheet: [send] hands the app an item, as when someone shares to Crispi.
class FakeShareSource implements ShareSource {
  FakeShareSource([Iterable<SharedItem> waiting = const []]) : _waiting = [...waiting];

  final List<SharedItem> _waiting;
  VoidCallback? _onShared;

  void send(SharedItem item) {
    _waiting.add(item);
    _onShared?.call();
  }

  @override
  Future<SharedItem?> take() async => _waiting.isEmpty ? null : _waiting.removeAt(0);

  @override
  void listen(VoidCallback onShared) => _onShared = onShared;

  @override
  void dispose() => _onShared = null;
}

/// Google's account picker: returns [token] (null = the person backed out) or throws [error].
class FakeGoogleAuth implements GoogleAuth {
  FakeGoogleAuth({this.token, this.error, this.supported = true});

  final GoogleIdToken? token;
  final Object? error;
  @override
  final bool supported;
  int signIns = 0;
  int signOuts = 0;

  @override
  Future<GoogleIdToken?> signIn() async {
    signIns++;
    if (error != null) throw error!;
    return token;
  }

  @override
  Future<void> signOut() async => signOuts++;
}

/// Records the timer notifications the app would post.
class FakeTimerNotifications implements TimerNotifications {
  /// Timer id → what its notification shows now: `running`, `done` or gone.
  final shown = <String, String>{};
  final pictures = <String, Uint8List?>{};
  final recipes = <String, String>{};

  @override
  Future<void> running(
    String id, {
    required TimerNotificationText text,
    required DateTime endsAt,
    Uint8List? picture,
  }) async {
    shown[id] = 'running';
    pictures[id] = picture;
    recipes[id] = text.recipe;
  }

  @override
  Future<void> done(String id, {required TimerNotificationText text, Uint8List? picture}) async =>
      shown[id] = 'done';

  @override
  Future<void> cancel(String id) async => shown.remove(id);
}

/// A photo is "loaded" as one byte for any recipe that has one.
class FakeTimerPictures extends TimerPictures {
  FakeTimerPictures() : super(FakeImageFiles());

  @override
  Future<Uint8List?> load(String? url) async => url == null ? null : Uint8List.fromList([1]);
}

/// The book's photos in memory: a photo's address is `mem://<n>`.
class FakeBookPhotos implements BookPhotos {
  final files = <String, List<int>>{};
  final downloaded = <String>[];

  @override
  Future<String> download(String id, String url) async {
    downloaded.add(url);
    return write(id, Uint8List.fromList([1]));
  }

  @override
  Future<String> write(String id, Uint8List bytes) async {
    final uri = 'mem://$id/${files.length}';
    files[uri] = bytes;
    return uri;
  }

  @override
  Future<void> remove(String uri) async => files.remove(uri);
}

/// Records image downloads without touching the network or the disk.
class FakeImageFiles implements ImageFiles {
  final stored = <String>{};
  @override
  Future<void> init() async {}
  @override
  File? localFile(String url) => stored.contains(url) ? File('/tmp/$url') : null;
  @override
  Future<void> download(String url) async => stored.add(url);
  @override
  Future<void> remove(String url) async => stored.remove(url);
}

/// In-memory comments, cooked posts, ratings, follows and collections.
class FakeSocialRepository implements SocialRepository {
  /// Who may read the profile's activity.
  ActivityVisibility profileVisibility = ActivityVisibility.followers;

  /// The badge on the profile: null for none, or 'chef' / 'creator'.
  String? profileBadge;

  final comments_ = <Comment>[
    Comment(
      id: 'c1',
      author: const Author(id: 'u2', handle: 'dana', displayName: 'דנה'),
      body: 'יצא מעולה!',
      createdAt: DateTime(2026, 11, 1),
      replies: [
        Comment(
          id: 'c2',
          parentId: 'c1',
          author: _author,
          body: 'תודה!',
          createdAt: DateTime(2026, 11, 2),
          byRecipeAuthor: true,
        ),
      ],
    ),
  ];
  final cooked_ = <CookedPost>[];
  final collections_ = [
    const CollectionEntry(id: 'saved', name: 'Saved', itemCount: 0, isDefault: true),
    const CollectionEntry(id: 'k1', name: 'ארוחות שישי', itemCount: 3),
  ];
  final inCollection = <String>{};
  final follows = <String>{};

  /// Users who follow the viewer.
  final followers = <String>{};
  final blocks = <String>{};
  final reports = <(ReportTarget, String, ReportReason, String?)>[];
  final sentComments = <(String, String?)>[];
  int? rated;
  int _ids = 0;

  @override
  Future<Paged<Comment>> comments(String recipeId, {String? cursor}) async =>
      Paged(List.of(comments_), null);

  @override
  Future<Comment> addComment(String recipeId, String body, {String? parentId}) async {
    sentComments.add((body, parentId));
    final c = Comment(
      id: 'n${_ids++}',
      parentId: parentId,
      author: _author,
      body: body,
      createdAt: DateTime(2026, 12, 1),
      canDelete: true,
      canEdit: true,
    );
    if (parentId == null) comments_.add(c);
    return c;
  }

  @override
  Future<void> deleteComment(String commentId) async =>
      comments_.removeWhere((c) => c.id == commentId);

  @override
  Future<Comment> editComment(String commentId, String body) async =>
      _changeComment(commentId, (c) => c.copyWith(body: body.trim(), edited: true));

  @override
  Future<Comment> setPinned(String commentId, bool pinned) async {
    // One pinned comment per recipe, as on the server.
    for (var i = 0; i < comments_.length; i++) {
      if (comments_[i].pinned) comments_[i] = comments_[i].copyWith(pinned: false);
    }
    final changed = _changeComment(commentId, (c) => c.copyWith(pinned: pinned));
    comments_.sort((a, b) => (b.pinned ? 1 : 0) - (a.pinned ? 1 : 0));
    return changed;
  }

  Comment _changeComment(String id, Comment Function(Comment) change) {
    for (var i = 0; i < comments_.length; i++) {
      final c = comments_[i];
      if (c.id == id) return comments_[i] = change(c);
      final r = c.replies.indexWhere((r) => r.id == id);
      if (r >= 0) {
        final replies = [...c.replies];
        replies[r] = change(replies[r]);
        comments_[i] = c.copyWith(replies: replies);
        return replies[r];
      }
    }
    throw StateError('no comment $id');
  }

  @override
  Future<Paged<CookedPost>> cooked(String recipeId, {String? cursor}) async =>
      Paged(List.of(cooked_), null);

  final deletedCooked = <String>[];

  @override
  Future<void> deleteCooked(String postId) async {
    deletedCooked.add(postId);
    cooked_.removeWhere((p) => p.id == postId);
  }

  /// The stars sent with the last post.
  int? cookedStars;

  @override
  Future<CookedPost> addCooked(
    String recipeId, {
    String note = '',
    List<String> mediaIds = const [],
    int? stars,
  }) async {
    cookedStars = stars;
    final p = CookedPost(
      id: 'p${_ids++}',
      user: _author,
      createdAt: DateTime(2026, 12, 1),
      note: note.trim().isEmpty ? null : note.trim(),
      photoUrls: [for (final id in mediaIds) 'https://media.test/$id.webp'],
      stars: stars,
    );
    cooked_.add(p);
    return p;
  }

  @override
  Future<RatingSummary> rate(String recipeId, int? stars) async {
    rated = stars;
    return (mine: stars, average: stars?.toDouble(), count: stars == null ? 0 : 1);
  }

  @override
  Future<Profile> profile(String handle) async => Profile(
    author: const Author(id: 'u2', handle: 'dana', displayName: 'דנה'),
    bio: 'אופה בסופי שבוע',
    recipeCount: 3,
    followerCount: 10,
    followingCount: 2,
    links: [ProfileLink(label: 'instagram', url: 'https://instagram.com/dana')],
    joined: DateTime(2026, 3, 4),
    activityVisibility: profileVisibility,
    verifiedCreator: profileBadge != null,
    verifiedChef: profileBadge == 'chef',
  );

  @override
  Future<Relationship> relationship(String userId) async => Relationship(
    following: follows.contains(userId),
    followedBy: followers.contains(userId),
    blocked: blocks.contains(userId),
  );

  @override
  Future<bool> setFollowing(String userId, bool follow) async {
    follow ? follows.add(userId) : follows.remove(userId);
    return follow;
  }

  @override
  Future<bool> setBlocked(String userId, bool block) async {
    block ? blocks.add(userId) : blocks.remove(userId);
    if (block) follows.remove(userId);
    return block;
  }

  @override
  Future<void> report(
    ReportTarget target,
    String id,
    ReportReason reason, {
    String? details,
    bool urgent = false,
  }) async {
    reports.add((target, id, reason, details));
    urgentReports.add(urgent);
  }

  /// Whether each report in [reports] was marked urgent.
  final urgentReports = <bool>[];

  /// Each reaction change, in order: what, which, and the emoji (null when taken back).
  final reactions = <(ReactionTarget, String, Reaction?)>[];

  @override
  Future<Reactions> react(ReactionTarget target, String id, Reaction? emoji) async {
    reactions.add((target, id, emoji));
    return Reactions(counts: [if (emoji != null) (emoji: emoji, count: 1)], mine: emoji);
  }

  @override
  Future<List<CollectionEntry>> collections(String recipeId) async => [
    for (final c in collections_)
      CollectionEntry(
        id: c.id,
        name: c.name,
        itemCount: c.itemCount,
        isDefault: c.isDefault,
        containsRecipe: inCollection.contains(c.id),
      ),
  ];

  @override
  Future<CollectionEntry> createCollection(String name) async {
    final c = CollectionEntry(id: 'k${_ids++}', name: name, itemCount: 0);
    collections_.add(c);
    return c;
  }

  @override
  Future<void> setInCollection(String collectionId, String recipeId, bool add) async =>
      add ? inCollection.add(collectionId) : inCollection.remove(collectionId);
}

/// Server-side cooking progress in memory.
class FakeCookingSessionRemote implements CookingSessionRemote {
  final sessions = <String, CookingProgress>{};
  bool offline = false;

  @override
  Future<CookingProgress?> get(String recipeId) async {
    if (offline) throw StateError('offline');
    return sessions[recipeId];
  }

  @override
  Future<void> put(String recipeId, CookingProgress progress) async {
    if (offline) throw StateError('offline');
    sessions[recipeId] = progress;
  }

  @override
  Future<void> delete(String recipeId) async {
    if (offline) throw StateError('offline');
    sessions.remove(recipeId);
  }
}

/// The activity feed, one page per scope, and the visibility the viewer last saved.
/// Keeps the welcome step's choices; [fail] makes saving throw.
class FakeWelcomeRepository implements WelcomeRepository {
  FakeWelcomeRepository({this.fail = false});
  final bool fail;
  final saved = <WelcomeChoices>[];

  @override
  Future<void> save(WelcomeChoices choices) async {
    if (fail) throw StateError('offline');
    saved.add(choices);
  }
}

/// Saves units in memory; [fail] makes every save throw.
class FakeUnitsRepository implements UnitsRepository {
  FakeUnitsRepository({this.fail = false});
  final bool fail;
  final saved = <Units>[];

  @override
  Future<Viewer> set(Units units) async {
    if (fail) throw StateError('offline');
    saved.add(units);
    return Viewer(
      id: sampleViewer.id,
      handle: sampleViewer.handle,
      displayName: sampleViewer.displayName,
      emailVerified: sampleViewer.emailVerified,
      defaultAvatar: sampleViewer.defaultAvatar,
      units: units,
    );
  }
}

class FakeActivityRepository implements ActivityRepository {
  FakeActivityRepository({
    Map<ActivityScope, List<ActivityItem>>? items,
    Map<String, List<ActivityItem>>? byUser,
    this.failSave = false,
  }) : items = items ?? {},
       byUser = byUser ?? {};

  final Map<ActivityScope, List<ActivityItem>> items;

  /// Each member's own activity, newest first, by user id.
  final Map<String, List<ActivityItem>> byUser;
  final bool failSave;
  final asked = <ActivityScope>[];
  final saved = <ActivityVisibility>[];

  @override
  Future<Paged<ActivityItem>> feed(ActivityScope scope, {String? cursor, int? limit}) async {
    asked.add(scope);
    final all = items[scope] ?? const <ActivityItem>[];
    return Paged(limit == null ? all : all.take(limit).toList(), null);
  }

  @override
  Future<Paged<ActivityItem>> ofUser(String userId, {String? cursor, int? limit}) async {
    final all = byUser[userId] ?? const <ActivityItem>[];
    return Paged(limit == null ? all : all.take(limit).toList(), null);
  }

  @override
  Future<Viewer> setVisibility(ActivityVisibility visibility) async {
    if (failSave) throw StateError('offline');
    saved.add(visibility);
    return Viewer(
      id: sampleViewer.id,
      handle: sampleViewer.handle,
      displayName: sampleViewer.displayName,
      emailVerified: sampleViewer.emailVerified,
      defaultAvatar: sampleViewer.defaultAvatar,
      activityVisibility: visibility,
    );
  }
}

/// The notifications inbox, one page, and which rows were marked read.
class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository({List<InboxItem>? items, this.failMark = false})
    : items = [...?items];

  final List<InboxItem> items;
  final bool failMark;
  final marked = <List<String>?>[];

  int get _unread => items.where((i) => !i.read).length;

  @override
  Future<Paged<InboxItem>> list({String? cursor}) async => Paged(List.of(items), null);

  @override
  Future<int> unreadCount() async => _unread;

  @override
  Future<int> markRead({List<String>? ids}) async {
    if (failMark) throw StateError('offline');
    marked.add(ids);
    for (var i = 0; i < items.length; i++) {
      if (ids == null || ids.contains(items[i].id)) items[i] = items[i].copyWith(read: true);
    }
    return _unread;
  }
}

/// A few notifications of each kind, for screenshots.
List<InboxItem> sampleInbox() {
  final now = DateTime.now();
  const dana = Author(id: 'u2', handle: 'dana', displayName: 'דנה לוי');
  const omer = Author(id: 'u3', handle: 'omer', displayName: 'עומר');
  return [
    InboxItem(
      id: 'n1',
      kind: InboxKind.comment,
      read: false,
      createdAt: now.subtract(const Duration(minutes: 12)),
      actor: dana,
      recipeTitle: 'שקשוקה ירוקה',
      excerpt: 'הוספתי קצת פטה בסוף, יצא מושלם',
    ),
    InboxItem(
      id: 'n2',
      kind: InboxKind.cooked,
      read: false,
      createdAt: now.subtract(const Duration(hours: 3)),
      actor: omer,
      recipeTitle: 'עוגת שמרים',
    ),
    InboxItem(
      id: 'n3',
      kind: InboxKind.announcement,
      read: true,
      createdAt: now.subtract(const Duration(days: 1)),
      title: 'חדש בקריספי: רשימת קניות',
      body: 'מוסיפים מצרכים ממתכון בלחיצה אחת.',
    ),
    InboxItem(
      id: 'n4',
      kind: InboxKind.follow,
      read: true,
      createdAt: now.subtract(const Duration(days: 2)),
      actor: dana,
    ),
  ];
}

/// The shopping list in memory. Like the server, adding a line that is already there (same text,
/// not yet bought) adds nothing.
class FakeShoppingRepository implements ShoppingRepository {
  FakeShoppingRepository({List<ShoppingItem>? items, this.failAdd = false}) : items = [...?items];

  final List<ShoppingItem> items;
  final bool failAdd;
  final added = <(List<String>, String?)>[];
  final cleared = <bool>[];
  var _next = 0;

  @override
  Future<List<ShoppingItem>> list() async => List.of(items);

  @override
  Future<List<ShoppingItem>> add(List<String> texts, {String? recipeId}) async {
    if (failAdd) throw StateError('offline');
    added.add((texts, recipeId));
    final rows = [
      for (final text in texts)
        if (!items.any((i) => i.text == text && !i.checked))
          ShoppingItem(
            id: 'new${_next++}',
            text: text,
            checked: false,
            createdAt: DateTime.now(),
            recipeId: recipeId,
          ),
    ];
    items.addAll(rows);
    return rows;
  }

  @override
  Future<void> setChecked(String id, bool checked) async {
    final i = items.indexWhere((i) => i.id == id);
    items[i] = items[i].copyWith(checked: checked);
  }

  @override
  Future<void> remove(String id) async => items.removeWhere((i) => i.id == id);

  @override
  Future<void> clear({required bool checkedOnly}) async {
    cleared.add(checkedOnly);
    items.removeWhere((i) => !checkedOnly || i.checked);
  }
}

/// A short shopping list, one line from a recipe and one already bought, for screenshots.
List<ShoppingItem> sampleShopping() => [
  ShoppingItem(id: 'g1', text: 'עגבניות שרי', checked: false, createdAt: DateTime(2026, 12, 3)),
  ShoppingItem(
    id: 'g2',
    text: '6 ביצים',
    checked: false,
    createdAt: DateTime(2026, 12, 3),
    recipeId: 'r1',
    recipeTitle: 'שקשוקה',
  ),
  ShoppingItem(id: 'g3', text: 'חלב', checked: true, createdAt: DateTime(2026, 12, 2)),
];

/// The person's own recipes on the server; [offline] makes every load fail.
class FakeMyRecipesRepository implements MyRecipesRepository {
  FakeMyRecipesRepository({List<MyRecipe>? items, this.offline = false}) : items = [...?items];

  final List<MyRecipe> items;
  bool offline;
  final asked = <MyRecipeStatus?>[];

  @override
  Future<Paged<MyRecipe>> list({MyRecipeStatus? status, String? cursor}) async {
    asked.add(status);
    if (offline) throw StateError('offline');
    return Paged([
      for (final r in items)
        if (status == null || r.status == status) r,
    ], null);
  }
}

List<MyRecipe> sampleMyRecipes() => [
  MyRecipe(
    id: 'w1',
    title: 'עוגת גזר של סבתא',
    status: MyRecipeStatus.draft,
    updatedAt: DateTime(2026, 12, 12),
  ),
  MyRecipe(
    id: 'p1',
    title: 'שקשוקה ירוקה',
    status: MyRecipeStatus.published,
    updatedAt: DateTime(2026, 12, 9),
  ),
  MyRecipe(
    id: 'p2',
    title: 'מרק עדשים כתומות',
    status: MyRecipeStatus.published,
    updatedAt: DateTime(2026, 12, 2),
    visibility: 'private',
  ),
  MyRecipe(
    id: 'a1',
    title: 'פסטה ברוטב עגבניות',
    status: MyRecipeStatus.archived,
    updatedAt: DateTime(2026, 11, 20),
  ),
];

/// Records reset and confirmation requests instead of sending mail; [fail] makes them throw.
class FakeAuthRecovery implements AuthRecovery {
  FakeAuthRecovery({this.fail});
  final Object? fail;
  final resetsFor = <String>[];
  var resends = 0;

  @override
  Future<void> forgotPassword(String email) async {
    if (fail != null) throw fail!;
    resetsFor.add(email);
  }

  @override
  Future<void> resendVerification() async {
    if (fail != null) throw fail!;
    resends++;
  }
}

/// The viewer's collections in memory. Each change is recorded so tests can check it reached
/// the server.
class FakeCollectionsRepository implements CollectionsRepository {
  FakeCollectionsRepository({
    List<CollectionInfo>? collections,
    Map<String, List<RecipeCardData>>? recipes,
  }) : collections = [...?collections],
       recipesIn = {...?recipes};

  final List<CollectionInfo> collections;
  final Map<String, List<RecipeCardData>> recipesIn;
  final deleted = <String>[];
  var _next = 0;

  @override
  Future<List<CollectionInfo>> mine() async => List.of(collections);

  @override
  Future<List<CollectionInfo>> publicOf(String userId) async => [
    for (final c in collections)
      if (c.ownerId == userId && c.isPublic) c,
  ];

  @override
  Future<CollectionInfo> get(String id) async =>
      collections.firstWhere((c) => c.id == id, orElse: () => throw StateError('missing $id'));

  @override
  Future<Paged<RecipeCardData>> recipes(String id, {String? cursor}) async =>
      Paged(List.of(recipesIn[id] ?? const <RecipeCardData>[]), null);

  @override
  Future<CollectionInfo> create(String name) async {
    final c = sampleCollection(id: 'new-${_next++}', name: name);
    collections.add(c);
    return c;
  }

  @override
  Future<CollectionInfo> rename(String id, String name) async =>
      _change(id, (c) => c.copyWith(name: name));

  @override
  Future<CollectionInfo> setPublic(String id, bool isPublic) async =>
      _change(id, (c) => c.copyWith(isPublic: isPublic));

  @override
  Future<void> delete(String id) async {
    deleted.add(id);
    collections.removeWhere((c) => c.id == id);
  }

  CollectionInfo _change(String id, CollectionInfo Function(CollectionInfo) change) {
    final i = collections.indexWhere((c) => c.id == id);
    return collections[i] = change(collections[i]);
  }
}

CollectionInfo sampleCollection({
  String id = 'c1',
  String name = 'ארוחות שישי',
  int itemCount = 0,
  bool isPublic = false,
  bool isDefault = false,
  String ownerId = 'u1',
}) => CollectionInfo(
  id: id,
  name: name,
  itemCount: itemCount,
  isPublic: isPublic,
  isDefault: isDefault,
  ownerId: ownerId,
  ownerHandle: ownerId == 'u1' ? 'noa_cooks' : 'other',
  ownerName: ownerId == 'u1' ? 'נועה כהן' : 'מישהו אחר',
);
