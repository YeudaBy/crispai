// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_line.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IngredientLine extends IngredientLine {
  @override
  final String id;
  @override
  final Quantity? quantity;
  @override
  final UnitRef? unit;
  @override
  final String? unitText;
  @override
  final String name;
  @override
  final String? note;
  @override
  final bool optional;
  @override
  final String rawText;
  @override
  final String? ingredientId;
  @override
  final num? parseConfidence;
  @override
  final String display;

  factory _$IngredientLine([void Function(IngredientLineBuilder)? updates]) =>
      (IngredientLineBuilder()..update(updates))._build();

  _$IngredientLine._(
      {required this.id,
      this.quantity,
      this.unit,
      this.unitText,
      required this.name,
      this.note,
      required this.optional,
      required this.rawText,
      this.ingredientId,
      this.parseConfidence,
      required this.display})
      : super._();
  @override
  IngredientLine rebuild(void Function(IngredientLineBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IngredientLineBuilder toBuilder() => IngredientLineBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IngredientLine &&
        id == other.id &&
        quantity == other.quantity &&
        unit == other.unit &&
        unitText == other.unitText &&
        name == other.name &&
        note == other.note &&
        optional == other.optional &&
        rawText == other.rawText &&
        ingredientId == other.ingredientId &&
        parseConfidence == other.parseConfidence &&
        display == other.display;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, quantity.hashCode);
    _$hash = $jc(_$hash, unit.hashCode);
    _$hash = $jc(_$hash, unitText.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, optional.hashCode);
    _$hash = $jc(_$hash, rawText.hashCode);
    _$hash = $jc(_$hash, ingredientId.hashCode);
    _$hash = $jc(_$hash, parseConfidence.hashCode);
    _$hash = $jc(_$hash, display.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IngredientLine')
          ..add('id', id)
          ..add('quantity', quantity)
          ..add('unit', unit)
          ..add('unitText', unitText)
          ..add('name', name)
          ..add('note', note)
          ..add('optional', optional)
          ..add('rawText', rawText)
          ..add('ingredientId', ingredientId)
          ..add('parseConfidence', parseConfidence)
          ..add('display', display))
        .toString();
  }
}

class IngredientLineBuilder
    implements Builder<IngredientLine, IngredientLineBuilder> {
  _$IngredientLine? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  QuantityBuilder? _quantity;
  QuantityBuilder get quantity => _$this._quantity ??= QuantityBuilder();
  set quantity(QuantityBuilder? quantity) => _$this._quantity = quantity;

  UnitRefBuilder? _unit;
  UnitRefBuilder get unit => _$this._unit ??= UnitRefBuilder();
  set unit(UnitRefBuilder? unit) => _$this._unit = unit;

  String? _unitText;
  String? get unitText => _$this._unitText;
  set unitText(String? unitText) => _$this._unitText = unitText;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  bool? _optional;
  bool? get optional => _$this._optional;
  set optional(bool? optional) => _$this._optional = optional;

  String? _rawText;
  String? get rawText => _$this._rawText;
  set rawText(String? rawText) => _$this._rawText = rawText;

  String? _ingredientId;
  String? get ingredientId => _$this._ingredientId;
  set ingredientId(String? ingredientId) => _$this._ingredientId = ingredientId;

  num? _parseConfidence;
  num? get parseConfidence => _$this._parseConfidence;
  set parseConfidence(num? parseConfidence) =>
      _$this._parseConfidence = parseConfidence;

  String? _display;
  String? get display => _$this._display;
  set display(String? display) => _$this._display = display;

  IngredientLineBuilder() {
    IngredientLine._defaults(this);
  }

  IngredientLineBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _quantity = $v.quantity?.toBuilder();
      _unit = $v.unit?.toBuilder();
      _unitText = $v.unitText;
      _name = $v.name;
      _note = $v.note;
      _optional = $v.optional;
      _rawText = $v.rawText;
      _ingredientId = $v.ingredientId;
      _parseConfidence = $v.parseConfidence;
      _display = $v.display;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IngredientLine other) {
    _$v = other as _$IngredientLine;
  }

  @override
  void update(void Function(IngredientLineBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IngredientLine build() => _build();

  _$IngredientLine _build() {
    _$IngredientLine _$result;
    try {
      _$result = _$v ??
          _$IngredientLine._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'IngredientLine', 'id'),
            quantity: _quantity?.build(),
            unit: _unit?.build(),
            unitText: unitText,
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'IngredientLine', 'name'),
            note: note,
            optional: BuiltValueNullFieldError.checkNotNull(
                optional, r'IngredientLine', 'optional'),
            rawText: BuiltValueNullFieldError.checkNotNull(
                rawText, r'IngredientLine', 'rawText'),
            ingredientId: ingredientId,
            parseConfidence: parseConfidence,
            display: BuiltValueNullFieldError.checkNotNull(
                display, r'IngredientLine', 'display'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'quantity';
        _quantity?.build();
        _$failedField = 'unit';
        _unit?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'IngredientLine', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
