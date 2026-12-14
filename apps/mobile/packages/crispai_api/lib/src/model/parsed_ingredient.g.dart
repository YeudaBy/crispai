// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parsed_ingredient.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ParsedIngredient extends ParsedIngredient {
  @override
  final String? section;
  @override
  final String rawText;
  @override
  final Quantity? quantity;
  @override
  final String? unitCode;
  @override
  final String name;
  @override
  final String? note;
  @override
  final bool optional;
  @override
  final num confidence;
  @override
  final IngredientRef? ingredient;

  factory _$ParsedIngredient(
          [void Function(ParsedIngredientBuilder)? updates]) =>
      (ParsedIngredientBuilder()..update(updates))._build();

  _$ParsedIngredient._(
      {this.section,
      required this.rawText,
      this.quantity,
      this.unitCode,
      required this.name,
      this.note,
      required this.optional,
      required this.confidence,
      this.ingredient})
      : super._();
  @override
  ParsedIngredient rebuild(void Function(ParsedIngredientBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ParsedIngredientBuilder toBuilder() =>
      ParsedIngredientBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ParsedIngredient &&
        section == other.section &&
        rawText == other.rawText &&
        quantity == other.quantity &&
        unitCode == other.unitCode &&
        name == other.name &&
        note == other.note &&
        optional == other.optional &&
        confidence == other.confidence &&
        ingredient == other.ingredient;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, section.hashCode);
    _$hash = $jc(_$hash, rawText.hashCode);
    _$hash = $jc(_$hash, quantity.hashCode);
    _$hash = $jc(_$hash, unitCode.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, optional.hashCode);
    _$hash = $jc(_$hash, confidence.hashCode);
    _$hash = $jc(_$hash, ingredient.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ParsedIngredient')
          ..add('section', section)
          ..add('rawText', rawText)
          ..add('quantity', quantity)
          ..add('unitCode', unitCode)
          ..add('name', name)
          ..add('note', note)
          ..add('optional', optional)
          ..add('confidence', confidence)
          ..add('ingredient', ingredient))
        .toString();
  }
}

class ParsedIngredientBuilder
    implements Builder<ParsedIngredient, ParsedIngredientBuilder> {
  _$ParsedIngredient? _$v;

  String? _section;
  String? get section => _$this._section;
  set section(String? section) => _$this._section = section;

  String? _rawText;
  String? get rawText => _$this._rawText;
  set rawText(String? rawText) => _$this._rawText = rawText;

  QuantityBuilder? _quantity;
  QuantityBuilder get quantity => _$this._quantity ??= QuantityBuilder();
  set quantity(QuantityBuilder? quantity) => _$this._quantity = quantity;

  String? _unitCode;
  String? get unitCode => _$this._unitCode;
  set unitCode(String? unitCode) => _$this._unitCode = unitCode;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  bool? _optional;
  bool? get optional => _$this._optional;
  set optional(bool? optional) => _$this._optional = optional;

  num? _confidence;
  num? get confidence => _$this._confidence;
  set confidence(num? confidence) => _$this._confidence = confidence;

  IngredientRefBuilder? _ingredient;
  IngredientRefBuilder get ingredient =>
      _$this._ingredient ??= IngredientRefBuilder();
  set ingredient(IngredientRefBuilder? ingredient) =>
      _$this._ingredient = ingredient;

  ParsedIngredientBuilder() {
    ParsedIngredient._defaults(this);
  }

  ParsedIngredientBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _section = $v.section;
      _rawText = $v.rawText;
      _quantity = $v.quantity?.toBuilder();
      _unitCode = $v.unitCode;
      _name = $v.name;
      _note = $v.note;
      _optional = $v.optional;
      _confidence = $v.confidence;
      _ingredient = $v.ingredient?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ParsedIngredient other) {
    _$v = other as _$ParsedIngredient;
  }

  @override
  void update(void Function(ParsedIngredientBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ParsedIngredient build() => _build();

  _$ParsedIngredient _build() {
    _$ParsedIngredient _$result;
    try {
      _$result = _$v ??
          _$ParsedIngredient._(
            section: section,
            rawText: BuiltValueNullFieldError.checkNotNull(
                rawText, r'ParsedIngredient', 'rawText'),
            quantity: _quantity?.build(),
            unitCode: unitCode,
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'ParsedIngredient', 'name'),
            note: note,
            optional: BuiltValueNullFieldError.checkNotNull(
                optional, r'ParsedIngredient', 'optional'),
            confidence: BuiltValueNullFieldError.checkNotNull(
                confidence, r'ParsedIngredient', 'confidence'),
            ingredient: _ingredient?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'quantity';
        _quantity?.build();

        _$failedField = 'ingredient';
        _ingredient?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ParsedIngredient', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
