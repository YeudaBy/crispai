// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'food_preferences_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const FoodPreferencesInDietEnum _$foodPreferencesInDietEnum_omnivore =
    const FoodPreferencesInDietEnum._('omnivore');
const FoodPreferencesInDietEnum _$foodPreferencesInDietEnum_pescatarian =
    const FoodPreferencesInDietEnum._('pescatarian');
const FoodPreferencesInDietEnum _$foodPreferencesInDietEnum_vegetarian =
    const FoodPreferencesInDietEnum._('vegetarian');
const FoodPreferencesInDietEnum _$foodPreferencesInDietEnum_vegan =
    const FoodPreferencesInDietEnum._('vegan');

FoodPreferencesInDietEnum _$foodPreferencesInDietEnumValueOf(String name) {
  switch (name) {
    case 'omnivore':
      return _$foodPreferencesInDietEnum_omnivore;
    case 'pescatarian':
      return _$foodPreferencesInDietEnum_pescatarian;
    case 'vegetarian':
      return _$foodPreferencesInDietEnum_vegetarian;
    case 'vegan':
      return _$foodPreferencesInDietEnum_vegan;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FoodPreferencesInDietEnum> _$foodPreferencesInDietEnumValues =
    BuiltSet<FoodPreferencesInDietEnum>(const <FoodPreferencesInDietEnum>[
  _$foodPreferencesInDietEnum_omnivore,
  _$foodPreferencesInDietEnum_pescatarian,
  _$foodPreferencesInDietEnum_vegetarian,
  _$foodPreferencesInDietEnum_vegan,
]);

const FoodPreferencesInKosherEnum _$foodPreferencesInKosherEnum_none =
    const FoodPreferencesInKosherEnum._('none');
const FoodPreferencesInKosherEnum _$foodPreferencesInKosherEnum_kosher =
    const FoodPreferencesInKosherEnum._('kosher');
const FoodPreferencesInKosherEnum _$foodPreferencesInKosherEnum_kosherSeparate =
    const FoodPreferencesInKosherEnum._('kosherSeparate');

FoodPreferencesInKosherEnum _$foodPreferencesInKosherEnumValueOf(String name) {
  switch (name) {
    case 'none':
      return _$foodPreferencesInKosherEnum_none;
    case 'kosher':
      return _$foodPreferencesInKosherEnum_kosher;
    case 'kosherSeparate':
      return _$foodPreferencesInKosherEnum_kosherSeparate;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FoodPreferencesInKosherEnum>
    _$foodPreferencesInKosherEnumValues =
    BuiltSet<FoodPreferencesInKosherEnum>(const <FoodPreferencesInKosherEnum>[
  _$foodPreferencesInKosherEnum_none,
  _$foodPreferencesInKosherEnum_kosher,
  _$foodPreferencesInKosherEnum_kosherSeparate,
]);

Serializer<FoodPreferencesInDietEnum> _$foodPreferencesInDietEnumSerializer =
    _$FoodPreferencesInDietEnumSerializer();
Serializer<FoodPreferencesInKosherEnum>
    _$foodPreferencesInKosherEnumSerializer =
    _$FoodPreferencesInKosherEnumSerializer();

class _$FoodPreferencesInDietEnumSerializer
    implements PrimitiveSerializer<FoodPreferencesInDietEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'omnivore': 'omnivore',
    'pescatarian': 'pescatarian',
    'vegetarian': 'vegetarian',
    'vegan': 'vegan',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'omnivore': 'omnivore',
    'pescatarian': 'pescatarian',
    'vegetarian': 'vegetarian',
    'vegan': 'vegan',
  };

  @override
  final Iterable<Type> types = const <Type>[FoodPreferencesInDietEnum];
  @override
  final String wireName = 'FoodPreferencesInDietEnum';

  @override
  Object serialize(Serializers serializers, FoodPreferencesInDietEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FoodPreferencesInDietEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FoodPreferencesInDietEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FoodPreferencesInKosherEnumSerializer
    implements PrimitiveSerializer<FoodPreferencesInKosherEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'none': 'none',
    'kosher': 'kosher',
    'kosherSeparate': 'kosher_separate',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'none': 'none',
    'kosher': 'kosher',
    'kosher_separate': 'kosherSeparate',
  };

  @override
  final Iterable<Type> types = const <Type>[FoodPreferencesInKosherEnum];
  @override
  final String wireName = 'FoodPreferencesInKosherEnum';

  @override
  Object serialize(Serializers serializers, FoodPreferencesInKosherEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FoodPreferencesInKosherEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FoodPreferencesInKosherEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FoodPreferencesIn extends FoodPreferencesIn {
  @override
  final FoodPreferencesInDietEnum? diet;
  @override
  final FoodPreferencesInKosherEnum? kosher;
  @override
  final BuiltList<String>? allergens;
  @override
  final bool? hideUnsuitable;

  factory _$FoodPreferencesIn(
          [void Function(FoodPreferencesInBuilder)? updates]) =>
      (FoodPreferencesInBuilder()..update(updates))._build();

  _$FoodPreferencesIn._(
      {this.diet, this.kosher, this.allergens, this.hideUnsuitable})
      : super._();
  @override
  FoodPreferencesIn rebuild(void Function(FoodPreferencesInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FoodPreferencesInBuilder toBuilder() =>
      FoodPreferencesInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FoodPreferencesIn &&
        diet == other.diet &&
        kosher == other.kosher &&
        allergens == other.allergens &&
        hideUnsuitable == other.hideUnsuitable;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, diet.hashCode);
    _$hash = $jc(_$hash, kosher.hashCode);
    _$hash = $jc(_$hash, allergens.hashCode);
    _$hash = $jc(_$hash, hideUnsuitable.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FoodPreferencesIn')
          ..add('diet', diet)
          ..add('kosher', kosher)
          ..add('allergens', allergens)
          ..add('hideUnsuitable', hideUnsuitable))
        .toString();
  }
}

class FoodPreferencesInBuilder
    implements Builder<FoodPreferencesIn, FoodPreferencesInBuilder> {
  _$FoodPreferencesIn? _$v;

  FoodPreferencesInDietEnum? _diet;
  FoodPreferencesInDietEnum? get diet => _$this._diet;
  set diet(FoodPreferencesInDietEnum? diet) => _$this._diet = diet;

  FoodPreferencesInKosherEnum? _kosher;
  FoodPreferencesInKosherEnum? get kosher => _$this._kosher;
  set kosher(FoodPreferencesInKosherEnum? kosher) => _$this._kosher = kosher;

  ListBuilder<String>? _allergens;
  ListBuilder<String> get allergens =>
      _$this._allergens ??= ListBuilder<String>();
  set allergens(ListBuilder<String>? allergens) =>
      _$this._allergens = allergens;

  bool? _hideUnsuitable;
  bool? get hideUnsuitable => _$this._hideUnsuitable;
  set hideUnsuitable(bool? hideUnsuitable) =>
      _$this._hideUnsuitable = hideUnsuitable;

  FoodPreferencesInBuilder() {
    FoodPreferencesIn._defaults(this);
  }

  FoodPreferencesInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _diet = $v.diet;
      _kosher = $v.kosher;
      _allergens = $v.allergens?.toBuilder();
      _hideUnsuitable = $v.hideUnsuitable;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FoodPreferencesIn other) {
    _$v = other as _$FoodPreferencesIn;
  }

  @override
  void update(void Function(FoodPreferencesInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FoodPreferencesIn build() => _build();

  _$FoodPreferencesIn _build() {
    _$FoodPreferencesIn _$result;
    try {
      _$result = _$v ??
          _$FoodPreferencesIn._(
            diet: diet,
            kosher: kosher,
            allergens: _allergens?.build(),
            hideUnsuitable: hideUnsuitable,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'allergens';
        _allergens?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'FoodPreferencesIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
