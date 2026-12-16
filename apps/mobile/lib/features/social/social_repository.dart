import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import '../activity/activity_repository.dart' show ActivityVisibility, activityVisibilityFrom;
import '../recipes/domain.dart';
import 'reaction_api.dart';
import 'reaction_model.dart';

/// Comments, cooked posts, ratings, follows and collections. Widgets use the entities below,
/// never the generated API models.

class Comment {
  const Comment({
    required this.id,
    required this.author,
    required this.body,
    required this.createdAt,
    this.parentId,
    this.pinned = false,
    this.byRecipeAuthor = false,
    this.canDelete = false,
    this.canEdit = false,
    this.edited = false,
    this.replies = const [],
    this.reactions = Reactions.none,
  });

  final String id;
  final String? parentId;
  final Author author;
  final String body;
  final DateTime createdAt;
  final bool pinned;
  final bool byRecipeAuthor;
  final bool canDelete;

  /// Only its writer can edit a comment.
  final bool canEdit;
  final bool edited;
  final List<Comment> replies;
  final Reactions reactions;

  Comment copyWith({String? body, bool? pinned, bool? edited, List<Comment>? replies}) => Comment(
    id: id,
    parentId: parentId,
    author: author,
    body: body ?? this.body,
    createdAt: createdAt,
    pinned: pinned ?? this.pinned,
    byRecipeAuthor: byRecipeAuthor,
    canDelete: canDelete,
    canEdit: canEdit,
    edited: edited ?? this.edited,
    replies: replies ?? this.replies,
    reactions: reactions,
  );
}

class CookedPost {
  const CookedPost({
    required this.id,
    required this.user,
    required this.createdAt,
    this.note,
    this.photoUrls = const [],
    this.stars,
    this.reactions = Reactions.none,
  });

  final String id;
  final Author user;
  final DateTime createdAt;
  final String? note;

  /// Up to four photos, in the order they were added.
  final List<String> photoUrls;

  /// How it turned out, when the person rated the recipe with the post.
  final int? stars;
  final Reactions reactions;
}

class Profile {
  const Profile({
    required this.author,
    this.bio,
    this.recipeCount = 0,
    this.followerCount = 0,
    this.followingCount = 0,
    this.verifiedCreator = false,
    this.verifiedChef = false,
    this.links = const [],
    this.joined,
    this.bannerUrl,
    this.activityVisibility = ActivityVisibility.followers,
  });

  final Author author;
  final String? bio;
  final int recipeCount;
  final int followerCount;
  final int followingCount;
  final bool verifiedCreator;

  /// The badge is the chef one (staff checked they cook for a living), not the creator one.
  final bool verifiedChef;

  /// Their own links (Instagram, a blog…), in the order they set.
  final List<ProfileLink> links;

  /// When they joined Crispi.
  final DateTime? joined;

  /// The wide photo across the top of their profile.
  final String? bannerUrl;

  /// Who may read their activity: it decides whether the profile shows an activity tab, a
  /// locked card in its place, or no tab at all.
  final ActivityVisibility activityVisibility;
}

class ProfileLink {
  const ProfileLink({required this.label, required this.url});

  /// `instagram`, `tiktok`, `youtube`, `facebook`, `x` or `website`.
  final String label;
  final String url;
}

/// How the viewer and another user stand.
class Relationship {
  const Relationship({this.following = false, this.followedBy = false, this.blocked = false});

  /// The viewer follows them.
  final bool following;

  /// They follow the viewer.
  final bool followedBy;

  /// The viewer has blocked them.
  final bool blocked;
}

class CollectionEntry {
  const CollectionEntry({
    required this.id,
    required this.name,
    required this.itemCount,
    this.isDefault = false,
    this.containsRecipe = false,
  });

  final String id;
  final String name;
  final int itemCount;
  final bool isDefault;
  final bool containsRecipe;
}

typedef RatingSummary = ({int? mine, double? average, int count});

/// What a report is about.
enum ReportTarget { recipe, comment, user, cookedPost }

/// Why it is reported, in the order the sheet lists them.
enum ReportReason { spam, abuse, copyright, dangerous, nsfw, other }

final socialRepositoryProvider = Provider<SocialRepository>(
  (ref) => ApiSocialRepository(ref.watch(apiProvider)),
);

abstract class SocialRepository {
  Future<Paged<Comment>> comments(String recipeId, {String? cursor});
  Future<Comment> addComment(String recipeId, String body, {String? parentId});
  Future<void> deleteComment(String commentId);
  Future<Comment> editComment(String commentId, String body);

  /// Pins a top-level comment to the top, or unpins it. Only the recipe's author can.
  Future<Comment> setPinned(String commentId, bool pinned);

  Future<Paged<CookedPost>> cooked(String recipeId, {String? cursor});

  /// Shares an "I made this" post: a note, up to four uploaded photos and, from someone who
  /// isn't the author, stars that also become their rating of the recipe.
  Future<CookedPost> addCooked(
    String recipeId, {
    String note = '',
    List<String> mediaIds = const [],
    int? stars,
  });

  /// Deletes one of the viewer's own "I cooked this" posts.
  Future<void> deleteCooked(String postId);

  /// [stars] 1–5, or null to clear the viewer's rating.
  Future<RatingSummary> rate(String recipeId, int? stars);

  Future<Profile> profile(String handle);

  /// Whether the viewer follows [userId], is followed by them, or has blocked them.
  Future<Relationship> relationship(String userId);
  Future<bool> setFollowing(String userId, bool follow);
  Future<bool> setBlocked(String userId, bool block);

  /// Sends a report to the moderators. [details] is optional free text. An [urgent] report
  /// (someone may get hurt) emails the staff at once.
  Future<void> report(
    ReportTarget target,
    String id,
    ReportReason reason, {
    String? details,
    bool urgent = false,
  });

  /// Sets the viewer's emoji on [id], or takes it back when [emoji] is null. Returns the new
  /// summary.
  Future<Reactions> react(ReactionTarget target, String id, Reaction? emoji);

  /// The viewer's collections, each marked with whether it holds [recipeId].
  Future<List<CollectionEntry>> collections(String recipeId);
  Future<CollectionEntry> createCollection(String name);
  Future<void> setInCollection(String collectionId, String recipeId, bool inCollection);
}

class ApiSocialRepository implements SocialRepository {
  ApiSocialRepository(this._api);
  final api.CrispaiApi _api;

  api.SocialApi get _social => _api.getSocialApi();

  @override
  Future<Paged<Comment>> comments(String recipeId, {String? cursor}) async {
    final page = (await _social.commentsList(recipeId: recipeId, cursor: cursor)).data!;
    return Paged(page.items.map(_comment).toList(), page.nextCursor);
  }

  @override
  Future<Comment> addComment(String recipeId, String body, {String? parentId}) async {
    final response = await _social.commentsCreate(
      recipeId: recipeId,
      commentIn: api.CommentIn(
        (b) => b
          ..body = body
          ..parentId = parentId,
      ),
    );
    return _comment(response.data!);
  }

  @override
  Future<void> deleteComment(String commentId) => _social.commentsDelete(commentId: commentId);

  @override
  Future<Comment> editComment(String commentId, String body) async {
    final response = await _social.commentsUpdate(
      commentId: commentId,
      commentUpdate: api.CommentUpdate((b) => b.body = body.trim()),
    );
    return _comment(response.data!);
  }

  @override
  Future<Comment> setPinned(String commentId, bool pinned) async {
    final response = await _social.commentsPin(
      commentId: commentId,
      commentPinIn: api.CommentPinIn((b) => b.pinned = pinned),
    );
    return _comment(response.data!);
  }

  @override
  Future<void> deleteCooked(String postId) => _social.cookedDelete(postId: postId);

  @override
  Future<Paged<CookedPost>> cooked(String recipeId, {String? cursor}) async {
    final page = (await _social.cookedList(recipeId: recipeId, cursor: cursor)).data!;
    return Paged(page.items.map(_cooked).toList(), page.nextCursor);
  }

  @override
  Future<CookedPost> addCooked(
    String recipeId, {
    String note = '',
    List<String> mediaIds = const [],
    int? stars,
  }) async {
    final response = await _social.cookedCreate(
      recipeId: recipeId,
      cookedIn: api.CookedIn(
        (b) => b
          ..note = note.trim().isEmpty ? null : note.trim()
          ..mediaIds = mediaIds.isEmpty ? null : ListBuilder(mediaIds)
          ..stars = stars,
      ),
    );
    return _cooked(response.data!);
  }

  @override
  Future<RatingSummary> rate(String recipeId, int? stars) async {
    final state = stars == null
        ? (await _social.recipesUnrate(recipeId: recipeId)).data!
        : (await _social.recipesRate(
            recipeId: recipeId,
            ratingIn: api.RatingIn((b) => b.stars = stars),
          )).data!;
    return (
      mine: state.rating,
      average: state.ratingAvg == null ? null : double.tryParse(state.ratingAvg!),
      count: state.ratingCount,
    );
  }

  @override
  Future<Profile> profile(String handle) async {
    final p = (await _api.getUsersApi().usersGet(handle: handle)).data!;
    return Profile(
      author: Author(
        id: p.id,
        handle: p.handle,
        displayName: p.displayName,
        avatarUrl: p.avatarUrl,
        defaultAvatar: avatarKey(p.defaultAvatar),
      ),
      bio: p.bio,
      recipeCount: p.recipeCount,
      followerCount: p.followerCount,
      followingCount: p.followingCount,
      verifiedCreator: p.isVerifiedCreator,
      verifiedChef: p.verificationKind == api.VerificationKind.chef,
      links: [for (final l in p.links) ProfileLink(label: l.label, url: l.url)],
      joined: p.createdAt,
      bannerUrl: p.bannerUrl,
      activityVisibility: activityVisibilityFrom(p.activityVisibility),
    );
  }

  @override
  Future<Relationship> relationship(String userId) async {
    final r = (await _social.usersRelationship(userId: userId)).data!;
    return Relationship(following: r.following, followedBy: r.followedBy, blocked: r.blocked);
  }

  @override
  Future<bool> setFollowing(String userId, bool follow) async {
    final r = follow
        ? await _social.usersFollow(userId: userId)
        : await _social.usersUnfollow(userId: userId);
    return r.data!.following;
  }

  @override
  Future<bool> setBlocked(String userId, bool block) async {
    final r = block
        ? await _social.usersBlock(userId: userId)
        : await _social.usersUnblock(userId: userId);
    return r.data!.blocked;
  }

  @override
  Future<void> report(
    ReportTarget target,
    String id,
    ReportReason reason, {
    String? details,
    bool urgent = false,
  }) {
    final note = details?.trim();
    return _api.getReportsApi().reportsCreate(
      reportIn: api.ReportIn(
        (b) => b
          ..targetType = switch (target) {
            ReportTarget.recipe => api.ReportTarget.recipe,
            ReportTarget.comment => api.ReportTarget.comment,
            ReportTarget.user => api.ReportTarget.user,
            ReportTarget.cookedPost => api.ReportTarget.cookedPost,
          }
          ..targetId = id
          ..reason = switch (reason) {
            ReportReason.spam => api.ReportReason.spam,
            ReportReason.abuse => api.ReportReason.abuse,
            ReportReason.copyright => api.ReportReason.copyright,
            ReportReason.dangerous => api.ReportReason.dangerous,
            ReportReason.nsfw => api.ReportReason.nsfw,
            ReportReason.other => api.ReportReason.other,
          }
          ..details = note == null || note.isEmpty ? null : note
          ..urgent = urgent,
      ),
    );
  }

  @override
  Future<Reactions> react(ReactionTarget target, String id, Reaction? emoji) async {
    final type = switch (target) {
      ReactionTarget.recipe => api.ReactionTarget.recipe,
      ReactionTarget.comment => api.ReactionTarget.comment,
      ReactionTarget.cookedPost => api.ReactionTarget.cookedPost,
    };
    final response = emoji == null
        ? await _social.reactionsRemove(targetType: type, targetId: id)
        : await _social.reactionsSet(
            targetType: type,
            targetId: id,
            reactionIn: api.ReactionIn((b) => b.emoji = reactionToApi(emoji)),
          );
    return reactionsFrom(response.data!);
  }

  @override
  Future<List<CollectionEntry>> collections(String recipeId) async {
    final list = (await _api.getCollectionsApi().collectionsListMine(recipeId: recipeId)).data;
    return [for (final c in list ?? <api.CollectionOut>[]) _collection(c)];
  }

  @override
  Future<CollectionEntry> createCollection(String name) async {
    final response = await _api.getCollectionsApi().collectionsCreate(
      collectionIn: api.CollectionIn((b) => b.name = name.trim()),
    );
    return _collection(response.data!);
  }

  @override
  Future<void> setInCollection(String collectionId, String recipeId, bool inCollection) async {
    final c = _api.getCollectionsApi();
    if (inCollection) {
      await c.collectionsAddItem(collectionId: collectionId, recipeId: recipeId);
    } else {
      await c.collectionsRemoveItem(collectionId: collectionId, recipeId: recipeId);
    }
  }

  Comment _comment(api.CommentOut c) => Comment(
    id: c.id,
    parentId: c.parentId,
    author: authorFrom(c.author),
    body: c.body,
    createdAt: c.createdAt,
    pinned: c.isPinned,
    byRecipeAuthor: c.isRecipeAuthor,
    canDelete: c.canDelete,
    canEdit: c.canEdit,
    edited: c.editedAt != null,
    replies: [for (final r in c.replies ?? <api.CommentOut>[]) _comment(r)],
    reactions: reactionsFrom(c.reactions),
  );

  CookedPost _cooked(api.CookedOut c) => CookedPost(
    id: c.id,
    user: authorFrom(c.user),
    createdAt: c.createdAt,
    note: c.note,
    photoUrls: [
      for (final m in (c.photos?.isNotEmpty ?? false) ? c.photos! : [if (c.photo != null) c.photo!])
        if (m.url != null) m.url!,
    ],
    stars: c.stars,
    reactions: reactionsFrom(c.reactions),
  );

  CollectionEntry _collection(api.CollectionOut c) => CollectionEntry(
    id: c.id,
    name: c.name,
    itemCount: c.itemCount,
    isDefault: c.isDefault,
    containsRecipe: c.containsRecipe ?? false,
  );
}
