import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import '../auth/session.dart';
import '../recipes/domain.dart';

/// The activity feed ("what's cooking"): who made, published or commented on which recipe.
/// Widgets use the entities below, never the generated API models.

enum ActivityKind { cooked, published, commented }

/// People you follow, or everyone on Crispi.
enum ActivityScope { following, everyone }

/// Who sees a member's activity in the feed. The order is the order the settings list them.
enum ActivityVisibility {
  /// Named, and only to people who follow them. The default.
  followers,

  /// Named, to everyone.
  public,

  /// To everyone, as "someone".
  anonymous,
}

class ActivityRecipe {
  const ActivityRecipe({
    required this.id,
    required this.title,
    required this.language,
    required this.author,
    this.coverUrl,
  });

  final String id;
  final String title;

  /// The recipe's own language: its title is shown in that direction.
  final String language;
  final Author author;
  final String? coverUrl;
}

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.kind,
    required this.recipe,
    required this.createdAt,
    this.actor,
    this.photoUrl,
    this.text,
  });

  final String id;
  final ActivityKind kind;

  /// Who did it, or null when they keep their activity anonymous ("someone").
  final Author? actor;
  final ActivityRecipe recipe;

  /// The photo from their "I made this", when there is one.
  final String? photoUrl;

  /// The note from their "I made this", or the start of their comment.
  final String? text;
  final DateTime createdAt;
}

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => ApiActivityRepository(ref.watch(apiProvider)),
);

abstract class ActivityRepository {
  Future<Paged<ActivityItem>> feed(ActivityScope scope, {String? cursor, int? limit});

  /// Saves who sees the viewer's activity, and returns the account as it now stands.
  Future<Viewer> setVisibility(ActivityVisibility visibility);
}

class ApiActivityRepository implements ActivityRepository {
  ApiActivityRepository(this._api);
  final api.CrispaiApi _api;

  @override
  Future<Paged<ActivityItem>> feed(ActivityScope scope, {String? cursor, int? limit}) async {
    final page = (await _api.getFeedApi().feedActivity(
      scope: api.ActivityScope.valueOf(scope.name),
      cursor: cursor,
      limit: limit ?? 20,
    )).data!;
    return Paged(page.items.map(_item).toList(), page.nextCursor);
  }

  @override
  Future<Viewer> setVisibility(ActivityVisibility visibility) async {
    final response = await _api.getMeApi().meUpdate(
      meUpdate: api.MeUpdate(
        (b) => b.activityVisibility = api.ActivityVisibility.valueOf(visibility.name),
      ),
    );
    return Viewer.fromMe(response.data!);
  }

  ActivityItem _item(api.ActivityItem a) => ActivityItem(
    id: a.id,
    kind: ActivityKind.values.byName(a.kind.name),
    actor: a.actor == null ? null : authorFrom(a.actor!),
    recipe: ActivityRecipe(
      id: a.recipe.id,
      title: a.recipe.title,
      language: a.recipe.language,
      author: authorFrom(a.recipe.author),
      coverUrl: a.recipe.cover?.url,
    ),
    photoUrl: a.photo?.url,
    text: a.text,
    createdAt: a.createdAt,
  );
}

/// The visibility the API sent, as the app's own value.
ActivityVisibility activityVisibilityFrom(api.ActivityVisibility v) =>
    ActivityVisibility.values.byName(v.name);
