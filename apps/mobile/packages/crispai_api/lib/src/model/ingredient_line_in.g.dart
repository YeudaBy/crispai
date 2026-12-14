// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_line_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IngredientLineIn extends IngredientLineIn {
  @override
  final IngredientLineInId? id;
  @override
  final QuantityIn? quantity;
  @override
  final String? unitCode;
  @override
  final String? unitText;
  @override
  final String name;
  @override
  final String? note;
  @override
  final bool? optional;
  @override
  final String? rawText;
  @override
  final String? ingredientId;
  @override
  final bool? unlinked;
  @override
  final num? parseConfidence;

  factory _$IngredientLineIn(
          [void Function(IngredientLineInBuilder)? updates]) =>
      (IngredientLineInBuilder()..update(updates))._build();

  _$IngredientLineIn._(
      {this.id,
      this.quantity,
      this.unitCode,
      this.unitText,
      required this.name,
      this.note,
      this.optional,
      this.rawText,
      this.ingredientId,
      this.unlinked,
      this.parseConfidence})
      : super._();
  @override
  IngredientLineIn rebuild(void Function(IngredientLineInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IngredientLineInBuilder toBuilder() =>
      IngredientLineInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IngredientLineIn &&
        id == other.id &&
        quantity == other.quantity &&
        unitCode == other.unitCode &&
        unitText == other.unitText &&
        name == other.name &&
        note == other.note &&
        optional == other.optional &&
        rawText == other.rawText &&
        ingredientId == other.ingredientId &&
        unlinked == other.unlinked &&
        parseConfidence == other.parseConfidence;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, quantity.hashCode);
    _$hash = $jc(_$hash, unitCode.hashCode);
    _$hash = $jc(_$hash, unitText.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, optional.hashCode);
    _$hash = $jc(_$hash, rawText.hashCode);
    _$hash = $jc(_$hash, ingredientId.hashCode);
    _$hash = $jc(_$hash, unlinked.hashCode);
    _$hash = $jc(_$hash, parseConfidence.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IngredientLineIn')
          ..add('id', id)
          ..add('quantity', quantity)
          ..add('unitCode', unitCode)
          ..add('unitText', unitText)
          ..add('name', name)
          ..add('note', note)
          ..add('optional', optional)
          ..add('rawText', rawText)
          ..add('ingredientId', ingredientId)
          ..add('unlinked', unlinked)
          ..add('parseConfidence', parseConfidence))
        .toString();
  }
}

class IngredientLineInBuilder
    implements Builder<IngredientLineIn, IngredientLineInBuilder> {
  _$IngredientLineIn? _$v;

  IngredientLineInIdBuilder? _id;
  IngredientLineInIdBuilder get id =>
      _$this._id ??= IngredientLineInIdBuilder();
  set id(IngredientLineInIdBuilder? id) => _$this._id = id;

  QuantityInBuilder? _quantity;
  QuantityInBuilder get quantity => _$this._quantity ??= QuantityInBuilder();
  set quantity(QuantityInBuilder? quantity) => _$this._quantity = quantity;

  String? _unitCode;
  String? get unitCode => _$this._unitCode;
  set unitCode(String? unitCode) => _$this._unitCode = unitCode;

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

  bool? _unlinked;
  bool? get unlinked => _$this._unlinked;
  set unlinked(bool? unlinked) => _$this._unlinked = unlinked;

  num? _parseConfidence;
  num? get parseConfidence => _$this._parseConfidence;
  set parseConfidence(num? parseConfidence) =>
      _$this._parseConfidence = parseConfidence;

  IngredientLineInBuilder() {
    IngredientLineIn._defaults(this);
  }

  IngredientLineInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id?.toBuilder();
      _quantity = $v.quantity?.toBuilder();
      _unitCode = $v.unitCode;
      _unitText = $v.unitText;
      _name = $v.name;
      _note = $v.note;
      _optional = $v.optional;
      _rawText = $v.rawText;
      _ingredientId = $v.ingredientId;
      _unlinked = $v.unlinked;
      _parseConfidence = $v.parseConfidence;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IngredientLineIn other) {
    _$v = other as _$IngredientLineIn;
  }

  @override
  void update(void Function(IngredientLineInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IngredientLineIn build() => _build();

  _$IngredientLineIn _build() {
    _$IngredientLineIn _$result;
    try {
      _$result = _$v ??
          _$IngredientLineIn._(
            id: _id?.build(),
            quantity: _quantity?.build(),
            unitCode: unitCode,
            unitText: unitText,
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'IngredientLineIn', 'name'),
            note: note,
            optional: optional,
            rawText: rawText,
            ingredientId: ingredientId,
            unlinked: unlinked,
            parseConfidence: parseConfidence,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'id';
        _id?.build();
        _$failedField = 'quantity';
        _quantity?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'IngredientLineIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
