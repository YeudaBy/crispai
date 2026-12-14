import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import '../recipes/domain.dart';

/// The viewer's collections, as the website's /saved and /collections/:id show them. Widgets
/// use [CollectionInfo], never the generated API models.

class CollectionInfo {
  const CollectionInfo({
    required this.id,
    required this.name,
    required this.itemCount,
    required this.isPublic,
    required this.ownerId,
    required this.ownerHandle,
    required this.ownerName,
    this.isDefault = false,
    this.description,
    this.coverUrl,
  });

  final String id;
  final String name;
  final int itemCount;
  final bool isPublic;

  /// The "Saved" collection every account has. It can't be renamed or deleted.
  final bool isDefault;
  final String? description;
  final String? coverUrl;
  final String ownerId;
  final String ownerHandle;
  final String ownerName;

  CollectionInfo copyWith({String? name, bool? isPublic}) => CollectionInfo(
    id: id,
    name: name ?? this.name,
    itemCount: itemCount,
    isPublic: isPublic ?? this.isPublic,
    isDefault: isDefault,
    description: description,
    coverUrl: coverUrl,
    ownerId: ownerId,
    ownerHandle: ownerHandle,
    ownerName: ownerName,
  );
}

final collectionsRepositoryProvider = Provider<CollectionsRepository>(
  (ref) => ApiCollectionsRepository(ref.watch(apiProvider)),
);

abstract class CollectionsRepository {
  Future<List<CollectionInfo>> mine();

  /// Someone's public collections, as their profile shows them.
  Future<List<CollectionInfo>> publicOf(String userId);
  Future<CollectionInfo> get(String id);
  Future<Paged<RecipeCardData>> recipes(String id, {String? cursor});
  Future<CollectionInfo> create(String name);
  Future<CollectionInfo> rename(String id, String name);
  Future<CollectionInfo> setPublic(String id, bool isPublic);
  Future<void> delete(String id);
}

class ApiCollectionsRepository implements CollectionsRepository {
  ApiCollectionsRepository(this._api);
  final api.CrispaiApi _api;

  api.CollectionsApi get _c => _api.getCollectionsApi();

  @override
  Future<List<CollectionInfo>> mine() async {
    final list = (await _c.collectionsListMine()).data;
    return [for (final c in list ?? <api.CollectionOut>[]) _info(c)];
  }

  @override
  Future<List<CollectionInfo>> publicOf(String userId) async {
    final list = (await _api.getSocialApi().usersCollections(userId: userId)).data;
    return [
      for (final c in list ?? <api.CollectionOut>[])
        if (c.visibility == api.CollectionVisibility.public) _info(c),
    ];
  }

  @override
  Future<CollectionInfo> get(String id) async =>
      _info((await _c.collectionsGet(collectionId: id)).data!);

  @override
  Future<Paged<RecipeCardData>> recipes(String id, {String? cursor}) async {
    final page = (await _c.collectionsRecipes(collectionId: id, cursor: cursor)).data;
    return Paged(page?.items.map(cardFrom).toList() ?? const [], page?.nextCursor);
  }

  @override
  Future<CollectionInfo> create(String name) async {
    final response = await _c.collectionsCreate(
      collectionIn: api.CollectionIn((b) => b.name = name.trim()),
    );
    return _info(response.data!);
  }

  @override
  Future<CollectionInfo> rename(String id, String name) => _update(id, (b) => b.name = name.trim());

  @override
  Future<CollectionInfo> setPublic(String id, bool isPublic) => _update(
    id,
    (b) => b.visibility = isPublic
        ? api.CollectionVisibility.public
        : api.CollectionVisibility.private,
  );

  @override
  Future<void> delete(String id) => _c.collectionsDelete(collectionId: id);

  Future<CollectionInfo> _update(
    String id,
    void Function(api.CollectionUpdateBuilder) change,
  ) async {
    final response = await _c.collectionsUpdate(
      collectionId: id,
      collectionUpdate: api.CollectionUpdate(change),
    );
    return _info(response.data!);
  }

  CollectionInfo _info(api.CollectionOut c) => CollectionInfo(
    id: c.id,
    name: c.name,
    itemCount: c.itemCount,
    isPublic: c.visibility == api.CollectionVisibility.public,
    isDefault: c.isDefault,
    description: c.description,
    coverUrl: c.cover?.url,
    ownerId: c.owner.id,
    ownerHandle: c.owner.handle,
    ownerName: c.owner.displayName,
  );
}
