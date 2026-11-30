// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parse_ingredients_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ParseIngredientsIn extends ParseIngredientsIn {
  @override
  final String text;

  factory _$ParseIngredientsIn(
          [void Function(ParseIngredientsInBuilder)? updates]) =>
      (ParseIngredientsInBuilder()..update(updates))._build();

  _$ParseIngredientsIn._({required this.text}) : super._();
  @override
  ParseIngredientsIn rebuild(
          void Function(ParseIngredientsInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ParseIngredientsInBuilder toBuilder() =>
      ParseIngredientsInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ParseIngredientsIn && text == other.text;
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
    return (newBuiltValueToStringHelper(r'ParseIngredientsIn')
          ..add('text', text))
        .toString();
  }
}

class ParseIngredientsInBuilder
    implements Builder<ParseIngredientsIn, ParseIngredientsInBuilder> {
  _$ParseIngredientsIn? _$v;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  ParseIngredientsInBuilder() {
    ParseIngredientsIn._defaults(this);
  }

  ParseIngredientsInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ParseIngredientsIn other) {
    _$v = other as _$ParseIngredientsIn;
  }

  @override
  void update(void Function(ParseIngredientsInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ParseIngredientsIn build() => _build();

  _$ParseIngredientsIn _build() {
    final _$result = _$v ??
        _$ParseIngredientsIn._(
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'ParseIngredientsIn', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
