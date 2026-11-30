// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collection_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CollectionIn extends CollectionIn {
  @override
  final String name;
  @override
  final String? description;
  @override
  final CollectionVisibility? visibility;

  factory _$CollectionIn([void Function(CollectionInBuilder)? updates]) =>
      (CollectionInBuilder()..update(updates))._build();

  _$CollectionIn._({required this.name, this.description, this.visibility})
      : super._();
  @override
  CollectionIn rebuild(void Function(CollectionInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CollectionInBuilder toBuilder() => CollectionInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CollectionIn &&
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
    return (newBuiltValueToStringHelper(r'CollectionIn')
          ..add('name', name)
          ..add('description', description)
          ..add('visibility', visibility))
        .toString();
  }
}

class CollectionInBuilder
    implements Builder<CollectionIn, CollectionInBuilder> {
  _$CollectionIn? _$v;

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

  CollectionInBuilder() {
    CollectionIn._defaults(this);
  }

  CollectionInBuilder get _$this {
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
  void replace(CollectionIn other) {
    _$v = other as _$CollectionIn;
  }

  @override
  void update(void Function(CollectionInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CollectionIn build() => _build();

  _$CollectionIn _build() {
    final _$result = _$v ??
        _$CollectionIn._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'CollectionIn', 'name'),
          description: description,
          visibility: visibility,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
