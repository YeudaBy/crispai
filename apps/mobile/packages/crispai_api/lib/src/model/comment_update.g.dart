// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CommentUpdate extends CommentUpdate {
  @override
  final String body;

  factory _$CommentUpdate([void Function(CommentUpdateBuilder)? updates]) =>
      (CommentUpdateBuilder()..update(updates))._build();

  _$CommentUpdate._({required this.body}) : super._();
  @override
  CommentUpdate rebuild(void Function(CommentUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CommentUpdateBuilder toBuilder() => CommentUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CommentUpdate && body == other.body;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, body.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CommentUpdate')..add('body', body))
        .toString();
  }
}

class CommentUpdateBuilder
    implements Builder<CommentUpdate, CommentUpdateBuilder> {
  _$CommentUpdate? _$v;

  String? _body;
  String? get body => _$this._body;
  set body(String? body) => _$this._body = body;

  CommentUpdateBuilder() {
    CommentUpdate._defaults(this);
  }

  CommentUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _body = $v.body;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CommentUpdate other) {
    _$v = other as _$CommentUpdate;
  }

  @override
  void update(void Function(CommentUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CommentUpdate build() => _build();

  _$CommentUpdate _build() {
    final _$result = _$v ??
        _$CommentUpdate._(
          body: BuiltValueNullFieldError.checkNotNull(
              body, r'CommentUpdate', 'body'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
