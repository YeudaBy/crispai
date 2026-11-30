// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'field_error.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FieldError extends FieldError {
  @override
  final BuiltList<FieldErrorLocInner> loc;
  @override
  final String code;
  @override
  final String message;
  @override
  final JsonObject? ctx;

  factory _$FieldError([void Function(FieldErrorBuilder)? updates]) =>
      (FieldErrorBuilder()..update(updates))._build();

  _$FieldError._(
      {required this.loc, required this.code, required this.message, this.ctx})
      : super._();
  @override
  FieldError rebuild(void Function(FieldErrorBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FieldErrorBuilder toBuilder() => FieldErrorBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FieldError &&
        loc == other.loc &&
        code == other.code &&
        message == other.message &&
        ctx == other.ctx;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, loc.hashCode);
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, ctx.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FieldError')
          ..add('loc', loc)
          ..add('code', code)
          ..add('message', message)
          ..add('ctx', ctx))
        .toString();
  }
}

class FieldErrorBuilder implements Builder<FieldError, FieldErrorBuilder> {
  _$FieldError? _$v;

  ListBuilder<FieldErrorLocInner>? _loc;
  ListBuilder<FieldErrorLocInner> get loc =>
      _$this._loc ??= ListBuilder<FieldErrorLocInner>();
  set loc(ListBuilder<FieldErrorLocInner>? loc) => _$this._loc = loc;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  JsonObject? _ctx;
  JsonObject? get ctx => _$this._ctx;
  set ctx(JsonObject? ctx) => _$this._ctx = ctx;

  FieldErrorBuilder() {
    FieldError._defaults(this);
  }

  FieldErrorBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _loc = $v.loc.toBuilder();
      _code = $v.code;
      _message = $v.message;
      _ctx = $v.ctx;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FieldError other) {
    _$v = other as _$FieldError;
  }

  @override
  void update(void Function(FieldErrorBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FieldError build() => _build();

  _$FieldError _build() {
    _$FieldError _$result;
    try {
      _$result = _$v ??
          _$FieldError._(
            loc: loc.build(),
            code: BuiltValueNullFieldError.checkNotNull(
                code, r'FieldError', 'code'),
            message: BuiltValueNullFieldError.checkNotNull(
                message, r'FieldError', 'message'),
            ctx: ctx,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'loc';
        loc.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'FieldError', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
