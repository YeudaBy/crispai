// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'food_preferences.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const FoodPreferencesDietEnum _$foodPreferencesDietEnum_omnivore =
    const FoodPreferencesDietEnum._('omnivore');
const FoodPreferencesDietEnum _$foodPreferencesDietEnum_pescatarian =
    const FoodPreferencesDietEnum._('pescatarian');
const FoodPreferencesDietEnum _$foodPreferencesDietEnum_vegetarian =
    const FoodPreferencesDietEnum._('vegetarian');
const FoodPreferencesDietEnum _$foodPreferencesDietEnum_vegan =
    const FoodPreferencesDietEnum._('vegan');

FoodPreferencesDietEnum _$foodPreferencesDietEnumValueOf(String name) {
  switch (name) {
    case 'omnivore':
      return _$foodPreferencesDietEnum_omnivore;
    case 'pescatarian':
      return _$foodPreferencesDietEnum_pescatarian;
    case 'vegetarian':
      return _$foodPreferencesDietEnum_vegetarian;
    case 'vegan':
      return _$foodPreferencesDietEnum_vegan;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FoodPreferencesDietEnum> _$foodPreferencesDietEnumValues =
    BuiltSet<FoodPreferencesDietEnum>(const <FoodPreferencesDietEnum>[
  _$foodPreferencesDietEnum_omnivore,
  _$foodPreferencesDietEnum_pescatarian,
  _$foodPreferencesDietEnum_vegetarian,
  _$foodPreferencesDietEnum_vegan,
]);

const FoodPreferencesKosherEnum _$foodPreferencesKosherEnum_none =
    const FoodPreferencesKosherEnum._('none');
const FoodPreferencesKosherEnum _$foodPreferencesKosherEnum_kosher =
    const FoodPreferencesKosherEnum._('kosher');
const FoodPreferencesKosherEnum _$foodPreferencesKosherEnum_kosherSeparate =
    const FoodPreferencesKosherEnum._('kosherSeparate');

FoodPreferencesKosherEnum _$foodPreferencesKosherEnumValueOf(String name) {
  switch (name) {
    case 'none':
      return _$foodPreferencesKosherEnum_none;
    case 'kosher':
      return _$foodPreferencesKosherEnum_kosher;
    case 'kosherSeparate':
      return _$foodPreferencesKosherEnum_kosherSeparate;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FoodPreferencesKosherEnum> _$foodPreferencesKosherEnumValues =
    BuiltSet<FoodPreferencesKosherEnum>(const <FoodPreferencesKosherEnum>[
  _$foodPreferencesKosherEnum_none,
  _$foodPreferencesKosherEnum_kosher,
  _$foodPreferencesKosherEnum_kosherSeparate,
]);

Serializer<FoodPreferencesDietEnum> _$foodPreferencesDietEnumSerializer =
    _$FoodPreferencesDietEnumSerializer();
Serializer<FoodPreferencesKosherEnum> _$foodPreferencesKosherEnumSerializer =
    _$FoodPreferencesKosherEnumSerializer();

class _$FoodPreferencesDietEnumSerializer
    implements PrimitiveSerializer<FoodPreferencesDietEnum> {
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
  final Iterable<Type> types = const <Type>[FoodPreferencesDietEnum];
  @override
  final String wireName = 'FoodPreferencesDietEnum';

  @override
  Object serialize(Serializers serializers, FoodPreferencesDietEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FoodPreferencesDietEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FoodPreferencesDietEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FoodPreferencesKosherEnumSerializer
    implements PrimitiveSerializer<FoodPreferencesKosherEnum> {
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
  final Iterable<Type> types = const <Type>[FoodPreferencesKosherEnum];
  @override
  final String wireName = 'FoodPreferencesKosherEnum';

  @override
  Object serialize(Serializers serializers, FoodPreferencesKosherEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FoodPreferencesKosherEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FoodPreferencesKosherEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FoodPreferences extends FoodPreferences {
  @override
  final FoodPreferencesDietEnum diet;
  @override
  final FoodPreferencesKosherEnum kosher;
  @override
  final BuiltList<String> allergens;
  @override
  final bool hideUnsuitable;
  @override
  final DateTime? askedAt;

  factory _$FoodPreferences([void Function(FoodPreferencesBuilder)? updates]) =>
      (FoodPreferencesBuilder()..update(updates))._build();

  _$FoodPreferences._(
      {required this.diet,
      required this.kosher,
      required this.allergens,
      required this.hideUnsuitable,
      this.askedAt})
      : super._();
  @override
  FoodPreferences rebuild(void Function(FoodPreferencesBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FoodPreferencesBuilder toBuilder() => FoodPreferencesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FoodPreferences &&
        diet == other.diet &&
        kosher == other.kosher &&
        allergens == other.allergens &&
        hideUnsuitable == other.hideUnsuitable &&
        askedAt == other.askedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, diet.hashCode);
    _$hash = $jc(_$hash, kosher.hashCode);
    _$hash = $jc(_$hash, allergens.hashCode);
    _$hash = $jc(_$hash, hideUnsuitable.hashCode);
    _$hash = $jc(_$hash, askedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FoodPreferences')
          ..add('diet', diet)
          ..add('kosher', kosher)
          ..add('allergens', allergens)
          ..add('hideUnsuitable', hideUnsuitable)
          ..add('askedAt', askedAt))
        .toString();
  }
}

class FoodPreferencesBuilder
    implements Builder<FoodPreferences, FoodPreferencesBuilder> {
  _$FoodPreferences? _$v;

  FoodPreferencesDietEnum? _diet;
  FoodPreferencesDietEnum? get diet => _$this._diet;
  set diet(FoodPreferencesDietEnum? diet) => _$this._diet = diet;

  FoodPreferencesKosherEnum? _kosher;
  FoodPreferencesKosherEnum? get kosher => _$this._kosher;
  set kosher(FoodPreferencesKosherEnum? kosher) => _$this._kosher = kosher;

  ListBuilder<String>? _allergens;
  ListBuilder<String> get allergens =>
      _$this._allergens ??= ListBuilder<String>();
  set allergens(ListBuilder<String>? allergens) =>
      _$this._allergens = allergens;

  bool? _hideUnsuitable;
  bool? get hideUnsuitable => _$this._hideUnsuitable;
  set hideUnsuitable(bool? hideUnsuitable) =>
      _$this._hideUnsuitable = hideUnsuitable;

  DateTime? _askedAt;
  DateTime? get askedAt => _$this._askedAt;
  set askedAt(DateTime? askedAt) => _$this._askedAt = askedAt;

  FoodPreferencesBuilder() {
    FoodPreferences._defaults(this);
  }

  FoodPreferencesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _diet = $v.diet;
      _kosher = $v.kosher;
      _allergens = $v.allergens.toBuilder();
      _hideUnsuitable = $v.hideUnsuitable;
      _askedAt = $v.askedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FoodPreferences other) {
    _$v = other as _$FoodPreferences;
  }

  @override
  void update(void Function(FoodPreferencesBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FoodPreferences build() => _build();

  _$FoodPreferences _build() {
    _$FoodPreferences _$result;
    try {
      _$result = _$v ??
          _$FoodPreferences._(
            diet: BuiltValueNullFieldError.checkNotNull(
                diet, r'FoodPreferences', 'diet'),
            kosher: BuiltValueNullFieldError.checkNotNull(
                kosher, r'FoodPreferences', 'kosher'),
            allergens: allergens.build(),
            hideUnsuitable: BuiltValueNullFieldError.checkNotNull(
                hideUnsuitable, r'FoodPreferences', 'hideUnsuitable'),
            askedAt: askedAt,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'allergens';
        allergens.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'FoodPreferences', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
