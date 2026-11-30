// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collection_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CollectionOut extends CollectionOut {
  @override
  final String id;
  @override
  final String name;
  @override
  final String? description;
  @override
  final CollectionVisibility visibility;
  @override
  final bool isDefault;
  @override
  final int itemCount;
  @override
  final MediaRef? cover;
  @override
  final UserSummary owner;
  @override
  final bool? containsRecipe;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  factory _$CollectionOut([void Function(CollectionOutBuilder)? updates]) =>
      (CollectionOutBuilder()..update(updates))._build();

  _$CollectionOut._(
      {required this.id,
      required this.name,
      this.description,
      required this.visibility,
      required this.isDefault,
      required this.itemCount,
      this.cover,
      required this.owner,
      this.containsRecipe,
      required this.createdAt,
      required this.updatedAt})
      : super._();
  @override
  CollectionOut rebuild(void Function(CollectionOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CollectionOutBuilder toBuilder() => CollectionOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CollectionOut &&
        id == other.id &&
        name == other.name &&
        description == other.description &&
        visibility == other.visibility &&
        isDefault == other.isDefault &&
        itemCount == other.itemCount &&
        cover == other.cover &&
        owner == other.owner &&
        containsRecipe == other.containsRecipe &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, visibility.hashCode);
    _$hash = $jc(_$hash, isDefault.hashCode);
    _$hash = $jc(_$hash, itemCount.hashCode);
    _$hash = $jc(_$hash, cover.hashCode);
    _$hash = $jc(_$hash, owner.hashCode);
    _$hash = $jc(_$hash, containsRecipe.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CollectionOut')
          ..add('id', id)
          ..add('name', name)
          ..add('description', description)
          ..add('visibility', visibility)
          ..add('isDefault', isDefault)
          ..add('itemCount', itemCount)
          ..add('cover', cover)
          ..add('owner', owner)
          ..add('containsRecipe', containsRecipe)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class CollectionOutBuilder
    implements Builder<CollectionOut, CollectionOutBuilder> {
  _$CollectionOut? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  CollectionVisibility? _visibility;
  CollectionVisibility? get visibility => _$this._visibility;
  set visibility(CollectionVisibility? visibility) =>
      _$this._visibility = visibility;

  bool? _isDefault;
  bool? get isDefault => _$this._isDefault;
  set isDefault(bool? isDefault) => _$this._isDefault = isDefault;

  int? _itemCount;
  int? get itemCount => _$this._itemCount;
  set itemCount(int? itemCount) => _$this._itemCount = itemCount;

  MediaRefBuilder? _cover;
  MediaRefBuilder get cover => _$this._cover ??= MediaRefBuilder();
  set cover(MediaRefBuilder? cover) => _$this._cover = cover;

  UserSummaryBuilder? _owner;
  UserSummaryBuilder get owner => _$this._owner ??= UserSummaryBuilder();
  set owner(UserSummaryBuilder? owner) => _$this._owner = owner;

  bool? _containsRecipe;
  bool? get containsRecipe => _$this._containsRecipe;
  set containsRecipe(bool? containsRecipe) =>
      _$this._containsRecipe = containsRecipe;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  CollectionOutBuilder() {
    CollectionOut._defaults(this);
  }

  CollectionOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _description = $v.description;
      _visibility = $v.visibility;
      _isDefault = $v.isDefault;
      _itemCount = $v.itemCount;
      _cover = $v.cover?.toBuilder();
      _owner = $v.owner.toBuilder();
      _containsRecipe = $v.containsRecipe;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CollectionOut other) {
    _$v = other as _$CollectionOut;
  }

  @override
  void update(void Function(CollectionOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CollectionOut build() => _build();

  _$CollectionOut _build() {
    _$CollectionOut _$result;
    try {
      _$result = _$v ??
          _$CollectionOut._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'CollectionOut', 'id'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'CollectionOut', 'name'),
            description: description,
            visibility: BuiltValueNullFieldError.checkNotNull(
                visibility, r'CollectionOut', 'visibility'),
            isDefault: BuiltValueNullFieldError.checkNotNull(
                isDefault, r'CollectionOut', 'isDefault'),
            itemCount: BuiltValueNullFieldError.checkNotNull(
                itemCount, r'CollectionOut', 'itemCount'),
            cover: _cover?.build(),
            owner: owner.build(),
            containsRecipe: containsRecipe,
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'CollectionOut', 'createdAt'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'CollectionOut', 'updatedAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'cover';
        _cover?.build();
        _$failedField = 'owner';
        owner.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CollectionOut', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
