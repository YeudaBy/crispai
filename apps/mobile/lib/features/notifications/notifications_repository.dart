import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_links.dart';
import '../../core/api.dart';
import '../auth/session.dart';
import '../recipes/domain.dart';

/// The in-app notifications inbox: who followed, liked, commented on, made or forked the
/// viewer's recipes, and messages from the Crispi team. The same list as the website's
/// /notifications. Widgets use [InboxItem], never the generated API models.

enum InboxKind { follow, like, comment, reply, fork, cooked, mention, system, announcement }

class InboxItem {
  const InboxItem({
    required this.id,
    required this.kind,
    required this.read,
    required this.createdAt,
    this.actor,
    this.recipeTitle,
    this.excerpt,
    this.title,
    this.body,
    this.location,
  });

  final String id;
  final InboxKind kind;
  final bool read;
  final DateTime createdAt;

  /// Who did it. Null for team messages, and when the account is gone.
  final Author? actor;

  /// The recipe it is about, in the recipe's own words.
  final String? recipeTitle;

  /// The start of the comment, for comments and replies.
  final String? excerpt;

  /// A team message's own title and text.
  final String? title;
  final String? body;

  /// Where tapping it goes in the app, or null when it opens nothing.
  final String? location;

  InboxItem copyWith({bool? read}) => InboxItem(
    id: id,
    kind: kind,
    read: read ?? this.read,
    createdAt: createdAt,
    actor: actor,
    recipeTitle: recipeTitle,
    excerpt: excerpt,
    title: title,
    body: body,
    location: location,
  );
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => ApiNotificationsRepository(ref.watch(apiProvider)),
);

/// How many notifications the viewer has not read; 0 when signed out or offline.
final unreadCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final viewer = ref.watch(sessionProvider).value;
  if (viewer == null) return 0;
  try {
    return await ref.watch(notificationsRepositoryProvider).unreadCount();
  } catch (_) {
    return 0;
  }
});

abstract class NotificationsRepository {
  Future<Paged<InboxItem>> list({String? cursor});
  Future<int> unreadCount();

  /// Marks [ids] read, or every notification when [ids] is null. Returns what is still unread.
  Future<int> markRead({List<String>? ids});
}

class ApiNotificationsRepository implements NotificationsRepository {
  ApiNotificationsRepository(this._api);
  final api.CrispaiApi _api;

  @override
  Future<Paged<InboxItem>> list({String? cursor}) async {
    final page = (await _api.getNotificationsApi().notificationsList(cursor: cursor)).data!;
    return Paged(page.items.map(inboxItemFrom).toList(), page.nextCursor);
  }

  @override
  Future<int> unreadCount() async =>
      (await _api.getNotificationsApi().notificationsUnreadCount()).data!.unread;

  @override
  Future<int> markRead({List<String>? ids}) async {
    final response = await _api.getNotificationsApi().notificationsMarkRead(
      notificationsReadIn: api.NotificationsReadIn((b) {
        if (ids != null) b.ids.replace(ids);
      }),
    );
    return response.data!.unread;
  }
}

String? _str(Object? value) => value is String && value.trim().isNotEmpty ? value.trim() : null;

/// The app's own copy of one notification. Links follow the website's (notification-list.tsx):
/// a team message opens its own path, a fork opens the new copy, anything about a recipe opens
/// the recipe, and the rest opens the person's profile.
InboxItem inboxItemFrom(api.NotificationOut n) {
  final data = n.data.isMap ? n.data.asMap : const <String, Object?>{};
  final announcement = n.type == api.NotificationType.system && n.entityType == 'announcement';
  final kind = announcement ? InboxKind.announcement : InboxKind.values.byName(n.type.name);
  final actor = n.actor == null ? null : authorFrom(n.actor!);
  final recipeId = _str(data['recipe_id']);

  String? path;
  if (announcement) {
    final url = _str(data['url']);
    if (url != null && url.startsWith('/') && !url.startsWith('//')) path = url;
  } else if (n.type == api.NotificationType.fork && n.entityId != null) {
    path = '/r/${n.entityId}';
  } else if (recipeId != null) {
    path = '/r/$recipeId';
  } else if (actor != null) {
    path = '/@${actor.handle}';
  }

  return InboxItem(
    id: n.id,
    kind: kind,
    read: n.read,
    createdAt: n.createdAt,
    actor: actor,
    recipeTitle: _str(data['recipe_title']),
    excerpt: _str(data['comment_excerpt']),
    title: announcement ? _str(data['title']) : null,
    body: announcement ? _str(data['body']) : null,
    location: path == null ? null : webLinkLocation(Uri.parse('https://app$path')),
  );
}
