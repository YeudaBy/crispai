// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_source.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelSource extends ModelSource {
  @override
  final SourceType type;
  @override
  final String? url;
  @override
  final String? name;

  factory _$ModelSource([void Function(ModelSourceBuilder)? updates]) =>
      (ModelSourceBuilder()..update(updates))._build();

  _$ModelSource._({required this.type, this.url, this.name}) : super._();
  @override
  ModelSource rebuild(void Function(ModelSourceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelSourceBuilder toBuilder() => ModelSourceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelSource &&
        type == other.type &&
        url == other.url &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, url.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelSource')
          ..add('type', type)
          ..add('url', url)
          ..add('name', name))
        .toString();
  }
}

class ModelSourceBuilder implements Builder<ModelSource, ModelSourceBuilder> {
  _$ModelSource? _$v;

  SourceType? _type;
  SourceType? get type => _$this._type;
  set type(SourceType? type) => _$this._type = type;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  ModelSourceBuilder() {
    ModelSource._defaults(this);
  }

  ModelSourceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _type = $v.type;
      _url = $v.url;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelSource other) {
    _$v = other as _$ModelSource;
  }

  @override
  void update(void Function(ModelSourceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelSource build() => _build();

  _$ModelSource _build() {
    final _$result = _$v ??
        _$ModelSource._(
          type: BuiltValueNullFieldError.checkNotNull(
              type, r'ModelSource', 'type'),
          url: url,
          name: name,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
