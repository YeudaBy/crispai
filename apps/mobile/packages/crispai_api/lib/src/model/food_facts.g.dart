// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'food_facts.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const FoodFactsDietLevelEnum _$foodFactsDietLevelEnum_vegan =
    const FoodFactsDietLevelEnum._('vegan');
const FoodFactsDietLevelEnum _$foodFactsDietLevelEnum_vegetarian =
    const FoodFactsDietLevelEnum._('vegetarian');
const FoodFactsDietLevelEnum _$foodFactsDietLevelEnum_pescatarian =
    const FoodFactsDietLevelEnum._('pescatarian');
const FoodFactsDietLevelEnum _$foodFactsDietLevelEnum_omnivore =
    const FoodFactsDietLevelEnum._('omnivore');

FoodFactsDietLevelEnum _$foodFactsDietLevelEnumValueOf(String name) {
  switch (name) {
    case 'vegan':
      return _$foodFactsDietLevelEnum_vegan;
    case 'vegetarian':
      return _$foodFactsDietLevelEnum_vegetarian;
    case 'pescatarian':
      return _$foodFactsDietLevelEnum_pescatarian;
    case 'omnivore':
      return _$foodFactsDietLevelEnum_omnivore;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FoodFactsDietLevelEnum> _$foodFactsDietLevelEnumValues =
    BuiltSet<FoodFactsDietLevelEnum>(const <FoodFactsDietLevelEnum>[
  _$foodFactsDietLevelEnum_vegan,
  _$foodFactsDietLevelEnum_vegetarian,
  _$foodFactsDietLevelEnum_pescatarian,
  _$foodFactsDietLevelEnum_omnivore,
]);

const FoodFactsKosherClassEnum _$foodFactsKosherClassEnum_parve =
    const FoodFactsKosherClassEnum._('parve');
const FoodFactsKosherClassEnum _$foodFactsKosherClassEnum_dairy =
    const FoodFactsKosherClassEnum._('dairy');
const FoodFactsKosherClassEnum _$foodFactsKosherClassEnum_meat =
    const FoodFactsKosherClassEnum._('meat');
const FoodFactsKosherClassEnum _$foodFactsKosherClassEnum_meatAndDairy =
    const FoodFactsKosherClassEnum._('meatAndDairy');
const FoodFactsKosherClassEnum _$foodFactsKosherClassEnum_notKosher =
    const FoodFactsKosherClassEnum._('notKosher');

FoodFactsKosherClassEnum _$foodFactsKosherClassEnumValueOf(String name) {
  switch (name) {
    case 'parve':
      return _$foodFactsKosherClassEnum_parve;
    case 'dairy':
      return _$foodFactsKosherClassEnum_dairy;
    case 'meat':
      return _$foodFactsKosherClassEnum_meat;
    case 'meatAndDairy':
      return _$foodFactsKosherClassEnum_meatAndDairy;
    case 'notKosher':
      return _$foodFactsKosherClassEnum_notKosher;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FoodFactsKosherClassEnum> _$foodFactsKosherClassEnumValues =
    BuiltSet<FoodFactsKosherClassEnum>(const <FoodFactsKosherClassEnum>[
  _$foodFactsKosherClassEnum_parve,
  _$foodFactsKosherClassEnum_dairy,
  _$foodFactsKosherClassEnum_meat,
  _$foodFactsKosherClassEnum_meatAndDairy,
  _$foodFactsKosherClassEnum_notKosher,
]);

Serializer<FoodFactsDietLevelEnum> _$foodFactsDietLevelEnumSerializer =
    _$FoodFactsDietLevelEnumSerializer();
Serializer<FoodFactsKosherClassEnum> _$foodFactsKosherClassEnumSerializer =
    _$FoodFactsKosherClassEnumSerializer();

class _$FoodFactsDietLevelEnumSerializer
    implements PrimitiveSerializer<FoodFactsDietLevelEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'vegan': 'vegan',
    'vegetarian': 'vegetarian',
    'pescatarian': 'pescatarian',
    'omnivore': 'omnivore',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'vegan': 'vegan',
    'vegetarian': 'vegetarian',
    'pescatarian': 'pescatarian',
    'omnivore': 'omnivore',
  };

  @override
  final Iterable<Type> types = const <Type>[FoodFactsDietLevelEnum];
  @override
  final String wireName = 'FoodFactsDietLevelEnum';

  @override
  Object serialize(Serializers serializers, FoodFactsDietLevelEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FoodFactsDietLevelEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FoodFactsDietLevelEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FoodFactsKosherClassEnumSerializer
    implements PrimitiveSerializer<FoodFactsKosherClassEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'parve': 'parve',
    'dairy': 'dairy',
    'meat': 'meat',
    'meatAndDairy': 'meat_and_dairy',
    'notKosher': 'not_kosher',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'parve': 'parve',
    'dairy': 'dairy',
    'meat': 'meat',
    'meat_and_dairy': 'meatAndDairy',
    'not_kosher': 'notKosher',
  };

  @override
  final Iterable<Type> types = const <Type>[FoodFactsKosherClassEnum];
  @override
  final String wireName = 'FoodFactsKosherClassEnum';

  @override
  Object serialize(Serializers serializers, FoodFactsKosherClassEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FoodFactsKosherClassEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FoodFactsKosherClassEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FoodFacts extends FoodFacts {
  @override
  final BuiltList<String>? allergens;
  @override
  final FoodFactsDietLevelEnum? dietLevel;
  @override
  final FoodFactsKosherClassEnum? kosherClass;

  factory _$FoodFacts([void Function(FoodFactsBuilder)? updates]) =>
      (FoodFactsBuilder()..update(updates))._build();

  _$FoodFacts._({this.allergens, this.dietLevel, this.kosherClass}) : super._();
  @override
  FoodFacts rebuild(void Function(FoodFactsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FoodFactsBuilder toBuilder() => FoodFactsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FoodFacts &&
        allergens == other.allergens &&
        dietLevel == other.dietLevel &&
        kosherClass == other.kosherClass;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, allergens.hashCode);
    _$hash = $jc(_$hash, dietLevel.hashCode);
    _$hash = $jc(_$hash, kosherClass.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FoodFacts')
          ..add('allergens', allergens)
          ..add('dietLevel', dietLevel)
          ..add('kosherClass', kosherClass))
        .toString();
  }
}

class FoodFactsBuilder implements Builder<FoodFacts, FoodFactsBuilder> {
  _$FoodFacts? _$v;

  ListBuilder<String>? _allergens;
  ListBuilder<String> get allergens =>
      _$this._allergens ??= ListBuilder<String>();
  set allergens(ListBuilder<String>? allergens) =>
      _$this._allergens = allergens;

  FoodFactsDietLevelEnum? _dietLevel;
  FoodFactsDietLevelEnum? get dietLevel => _$this._dietLevel;
  set dietLevel(FoodFactsDietLevelEnum? dietLevel) =>
      _$this._dietLevel = dietLevel;

  FoodFactsKosherClassEnum? _kosherClass;
  FoodFactsKosherClassEnum? get kosherClass => _$this._kosherClass;
  set kosherClass(FoodFactsKosherClassEnum? kosherClass) =>
      _$this._kosherClass = kosherClass;

  FoodFactsBuilder() {
    FoodFacts._defaults(this);
  }

  FoodFactsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _allergens = $v.allergens?.toBuilder();
      _dietLevel = $v.dietLevel;
      _kosherClass = $v.kosherClass;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FoodFacts other) {
    _$v = other as _$FoodFacts;
  }

  @override
  void update(void Function(FoodFactsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FoodFacts build() => _build();

  _$FoodFacts _build() {
    _$FoodFacts _$result;
    try {
      _$result = _$v ??
          _$FoodFacts._(
            allergens: _allergens?.build(),
            dietLevel: dietLevel,
            kosherClass: kosherClass,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'allergens';
        _allergens?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'FoodFacts', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
