//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'food_preferences.g.dart';

/// What you don't eat. Only you can see it.
///
/// Properties:
/// * [diet] - The strictest diet you keep. omnivore = no limit.
/// * [kosher] - none, kosher (no non-kosher ingredients) or kosher_separate (also no meat and dairy together).
/// * [allergens] - Allergen codes from /v1/taxonomy/allergens. Shellfish only counts when kosher is none, since a kosher kitchen has none anyway.
/// * [hideUnsuitable] - Leave unsuitable recipes out of lists. When false they stay, with a mark.
/// * [askedAt] 
@BuiltValue()
abstract class FoodPreferences implements Built<FoodPreferences, FoodPreferencesBuilder> {
  /// The strictest diet you keep. omnivore = no limit.
  @BuiltValueField(wireName: r'diet')
  FoodPreferencesDietEnum get diet;
  // enum dietEnum {  omnivore,  pescatarian,  vegetarian,  vegan,  };

  /// none, kosher (no non-kosher ingredients) or kosher_separate (also no meat and dairy together).
  @BuiltValueField(wireName: r'kosher')
  FoodPreferencesKosherEnum get kosher;
  // enum kosherEnum {  none,  kosher,  kosher_separate,  };

  /// Allergen codes from /v1/taxonomy/allergens. Shellfish only counts when kosher is none, since a kosher kitchen has none anyway.
  @BuiltValueField(wireName: r'allergens')
  BuiltList<String> get allergens;

  /// Leave unsuitable recipes out of lists. When false they stay, with a mark.
  @BuiltValueField(wireName: r'hide_unsuitable')
  bool get hideUnsuitable;

  @BuiltValueField(wireName: r'asked_at')
  DateTime? get askedAt;

  FoodPreferences._();

  factory FoodPreferences([void updates(FoodPreferencesBuilder b)]) = _$FoodPreferences;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FoodPreferencesBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FoodPreferences> get serializer => _$FoodPreferencesSerializer();
}

class _$FoodPreferencesSerializer implements PrimitiveSerializer<FoodPreferences> {
  @override
  final Iterable<Type> types = const [FoodPreferences, _$FoodPreferences];

  @override
  final String wireName = r'FoodPreferences';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FoodPreferences object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'diet';
    yield serializers.serialize(
      object.diet,
      specifiedType: const FullType(FoodPreferencesDietEnum),
    );
    yield r'kosher';
    yield serializers.serialize(
      object.kosher,
      specifiedType: const FullType(FoodPreferencesKosherEnum),
    );
    yield r'allergens';
    yield serializers.serialize(
      object.allergens,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'hide_unsuitable';
    yield serializers.serialize(
      object.hideUnsuitable,
      specifiedType: const FullType(bool),
    );
    yield r'asked_at';
    yield object.askedAt == null ? null : serializers.serialize(
      object.askedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    FoodPreferences object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FoodPreferencesBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'diet':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FoodPreferencesDietEnum),
          ) as FoodPreferencesDietEnum;
          result.diet = valueDes;
          break;
        case r'kosher':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FoodPreferencesKosherEnum),
          ) as FoodPreferencesKosherEnum;
          result.kosher = valueDes;
          break;
        case r'allergens':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.allergens.replace(valueDes);
          break;
        case r'hide_unsuitable':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.hideUnsuitable = valueDes;
          break;
        case r'asked_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.askedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FoodPreferences deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FoodPreferencesBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

class FoodPreferencesDietEnum extends EnumClass {

  /// The strictest diet you keep. omnivore = no limit.
  @BuiltValueEnumConst(wireName: r'omnivore')
  static const FoodPreferencesDietEnum omnivore = _$foodPreferencesDietEnum_omnivore;
  /// The strictest diet you keep. omnivore = no limit.
  @BuiltValueEnumConst(wireName: r'pescatarian')
  static const FoodPreferencesDietEnum pescatarian = _$foodPreferencesDietEnum_pescatarian;
  /// The strictest diet you keep. omnivore = no limit.
  @BuiltValueEnumConst(wireName: r'vegetarian')
  static const FoodPreferencesDietEnum vegetarian = _$foodPreferencesDietEnum_vegetarian;
  /// The strictest diet you keep. omnivore = no limit.
  @BuiltValueEnumConst(wireName: r'vegan')
  static const FoodPreferencesDietEnum vegan = _$foodPreferencesDietEnum_vegan;

  static Serializer<FoodPreferencesDietEnum> get serializer => _$foodPreferencesDietEnumSerializer;

  const FoodPreferencesDietEnum._(String name): super(name);

  static BuiltSet<FoodPreferencesDietEnum> get values => _$foodPreferencesDietEnumValues;
  static FoodPreferencesDietEnum valueOf(String name) => _$foodPreferencesDietEnumValueOf(name);
}

class FoodPreferencesKosherEnum extends EnumClass {

  /// none, kosher (no non-kosher ingredients) or kosher_separate (also no meat and dairy together).
  @BuiltValueEnumConst(wireName: r'none')
  static const FoodPreferencesKosherEnum none = _$foodPreferencesKosherEnum_none;
  /// none, kosher (no non-kosher ingredients) or kosher_separate (also no meat and dairy together).
  @BuiltValueEnumConst(wireName: r'kosher')
  static const FoodPreferencesKosherEnum kosher = _$foodPreferencesKosherEnum_kosher;
  /// none, kosher (no non-kosher ingredients) or kosher_separate (also no meat and dairy together).
  @BuiltValueEnumConst(wireName: r'kosher_separate')
  static const FoodPreferencesKosherEnum kosherSeparate = _$foodPreferencesKosherEnum_kosherSeparate;

  static Serializer<FoodPreferencesKosherEnum> get serializer => _$foodPreferencesKosherEnumSerializer;

  const FoodPreferencesKosherEnum._(String name): super(name);

  static BuiltSet<FoodPreferencesKosherEnum> get values => _$foodPreferencesKosherEnumValues;
  static FoodPreferencesKosherEnum valueOf(String name) => _$foodPreferencesKosherEnumValueOf(name);
}

