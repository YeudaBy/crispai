// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parse_timers_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ParseTimersIn extends ParseTimersIn {
  @override
  final String text;

  factory _$ParseTimersIn([void Function(ParseTimersInBuilder)? updates]) =>
      (ParseTimersInBuilder()..update(updates))._build();

  _$ParseTimersIn._({required this.text}) : super._();
  @override
  ParseTimersIn rebuild(void Function(ParseTimersInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ParseTimersInBuilder toBuilder() => ParseTimersInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ParseTimersIn && text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ParseTimersIn')..add('text', text))
        .toString();
  }
}

class ParseTimersInBuilder
    implements Builder<ParseTimersIn, ParseTimersInBuilder> {
  _$ParseTimersIn? _$v;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  ParseTimersInBuilder() {
    ParseTimersIn._defaults(this);
  }

  ParseTimersInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ParseTimersIn other) {
    _$v = other as _$ParseTimersIn;
  }

  @override
  void update(void Function(ParseTimersInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ParseTimersIn build() => _build();

  _$ParseTimersIn _build() {
    final _$result = _$v ??
        _$ParseTimersIn._(
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'ParseTimersIn', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
