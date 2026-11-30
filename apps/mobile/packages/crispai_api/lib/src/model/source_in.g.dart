// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SourceIn extends SourceIn {
  @override
  final SourceType? type;
  @override
  final String? url;
  @override
  final String? name;

  factory _$SourceIn([void Function(SourceInBuilder)? updates]) =>
      (SourceInBuilder()..update(updates))._build();

  _$SourceIn._({this.type, this.url, this.name}) : super._();
  @override
  SourceIn rebuild(void Function(SourceInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SourceInBuilder toBuilder() => SourceInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SourceIn &&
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
    return (newBuiltValueToStringHelper(r'SourceIn')
          ..add('type', type)
          ..add('url', url)
          ..add('name', name))
        .toString();
  }
}

class SourceInBuilder implements Builder<SourceIn, SourceInBuilder> {
  _$SourceIn? _$v;

  SourceType? _type;
  SourceType? get type => _$this._type;
  set type(SourceType? type) => _$this._type = type;

  String? _url;
  String? get url => _$this._url;
  set url(String? url) => _$this._url = url;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  SourceInBuilder() {
    SourceIn._defaults(this);
  }

  SourceInBuilder get _$this {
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
  void replace(SourceIn other) {
    _$v = other as _$SourceIn;
  }

  @override
  void update(void Function(SourceInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SourceIn build() => _build();

  _$SourceIn _build() {
    final _$result = _$v ??
        _$SourceIn._(
          type: type,
          url: url,
          name: name,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
