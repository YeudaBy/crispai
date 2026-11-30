// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CommentIn extends CommentIn {
  @override
  final String body;
  @override
  final String? parentId;

  factory _$CommentIn([void Function(CommentInBuilder)? updates]) =>
      (CommentInBuilder()..update(updates))._build();

  _$CommentIn._({required this.body, this.parentId}) : super._();
  @override
  CommentIn rebuild(void Function(CommentInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CommentInBuilder toBuilder() => CommentInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CommentIn &&
        body == other.body &&
        parentId == other.parentId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, body.hashCode);
    _$hash = $jc(_$hash, parentId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CommentIn')
          ..add('body', body)
          ..add('parentId', parentId))
        .toString();
  }
}

class CommentInBuilder implements Builder<CommentIn, CommentInBuilder> {
  _$CommentIn? _$v;

  String? _body;
  String? get body => _$this._body;
  set body(String? body) => _$this._body = body;

  String? _parentId;
  String? get parentId => _$this._parentId;
  set parentId(String? parentId) => _$this._parentId = parentId;

  CommentInBuilder() {
    CommentIn._defaults(this);
  }

  CommentInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _body = $v.body;
      _parentId = $v.parentId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CommentIn other) {
    _$v = other as _$CommentIn;
  }

  @override
  void update(void Function(CommentInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CommentIn build() => _build();

  _$CommentIn _build() {
    final _$result = _$v ??
        _$CommentIn._(
          body:
              BuiltValueNullFieldError.checkNotNull(body, r'CommentIn', 'body'),
          parentId: parentId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
