// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collection_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CollectionUpdate extends CollectionUpdate {
  @override
  final String? name;
  @override
  final String? description;
  @override
  final CollectionVisibility? visibility;

  factory _$CollectionUpdate(
          [void Function(CollectionUpdateBuilder)? updates]) =>
      (CollectionUpdateBuilder()..update(updates))._build();

  _$CollectionUpdate._({this.name, this.description, this.visibility})
      : super._();
  @override
  CollectionUpdate rebuild(void Function(CollectionUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CollectionUpdateBuilder toBuilder() =>
      CollectionUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CollectionUpdate &&
        name == other.name &&
        description == other.description &&
        visibility == other.visibility;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, visibility.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CollectionUpdate')
          ..add('name', name)
          ..add('description', description)
          ..add('visibility', visibility))
        .toString();
  }
}

class CollectionUpdateBuilder
    implements Builder<CollectionUpdate, CollectionUpdateBuilder> {
  _$CollectionUpdate? _$v;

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

  CollectionUpdateBuilder() {
    CollectionUpdate._defaults(this);
  }

  CollectionUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _description = $v.description;
      _visibility = $v.visibility;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CollectionUpdate other) {
    _$v = other as _$CollectionUpdate;
  }

  @override
  void update(void Function(CollectionUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CollectionUpdate build() => _build();

  _$CollectionUpdate _build() {
    final _$result = _$v ??
        _$CollectionUpdate._(
          name: name,
          description: description,
          visibility: visibility,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
