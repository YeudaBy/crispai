// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_pin_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CommentPinIn extends CommentPinIn {
  @override
  final bool pinned;

  factory _$CommentPinIn([void Function(CommentPinInBuilder)? updates]) =>
      (CommentPinInBuilder()..update(updates))._build();

  _$CommentPinIn._({required this.pinned}) : super._();
  @override
  CommentPinIn rebuild(void Function(CommentPinInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CommentPinInBuilder toBuilder() => CommentPinInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CommentPinIn && pinned == other.pinned;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, pinned.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CommentPinIn')..add('pinned', pinned))
        .toString();
  }
}

class CommentPinInBuilder
    implements Builder<CommentPinIn, CommentPinInBuilder> {
  _$CommentPinIn? _$v;

  bool? _pinned;
  bool? get pinned => _$this._pinned;
  set pinned(bool? pinned) => _$this._pinned = pinned;

  CommentPinInBuilder() {
    CommentPinIn._defaults(this);
  }

  CommentPinInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _pinned = $v.pinned;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CommentPinIn other) {
    _$v = other as _$CommentPinIn;
  }

  @override
  void update(void Function(CommentPinInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CommentPinIn build() => _build();

  _$CommentPinIn _build() {
    final _$result = _$v ??
        _$CommentPinIn._(
          pinned: BuiltValueNullFieldError.checkNotNull(
              pinned, r'CommentPinIn', 'pinned'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
