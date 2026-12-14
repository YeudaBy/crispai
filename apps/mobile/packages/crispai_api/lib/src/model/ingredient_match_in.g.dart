// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_match_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IngredientMatchIn extends IngredientMatchIn {
  @override
  final BuiltList<String> names;

  factory _$IngredientMatchIn(
          [void Function(IngredientMatchInBuilder)? updates]) =>
      (IngredientMatchInBuilder()..update(updates))._build();

  _$IngredientMatchIn._({required this.names}) : super._();
  @override
  IngredientMatchIn rebuild(void Function(IngredientMatchInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IngredientMatchInBuilder toBuilder() =>
      IngredientMatchInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IngredientMatchIn && names == other.names;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, names.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IngredientMatchIn')
          ..add('names', names))
        .toString();
  }
}

class IngredientMatchInBuilder
    implements Builder<IngredientMatchIn, IngredientMatchInBuilder> {
  _$IngredientMatchIn? _$v;

  ListBuilder<String>? _names;
  ListBuilder<String> get names => _$this._names ??= ListBuilder<String>();
  set names(ListBuilder<String>? names) => _$this._names = names;

  IngredientMatchInBuilder() {
    IngredientMatchIn._defaults(this);
  }

  IngredientMatchInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _names = $v.names.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IngredientMatchIn other) {
    _$v = other as _$IngredientMatchIn;
  }

  @override
  void update(void Function(IngredientMatchInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IngredientMatchIn build() => _build();

  _$IngredientMatchIn _build() {
    _$IngredientMatchIn _$result;
    try {
      _$result = _$v ??
          _$IngredientMatchIn._(
            names: names.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'names';
        names.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'IngredientMatchIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
