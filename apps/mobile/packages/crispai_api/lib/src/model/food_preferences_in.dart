//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'food_preferences_in.g.dart';

/// FoodPreferencesIn
///
/// Properties:
/// * [diet] 
/// * [kosher] 
/// * [allergens] 
/// * [hideUnsuitable] 
@BuiltValue()
abstract class FoodPreferencesIn implements Built<FoodPreferencesIn, FoodPreferencesInBuilder> {
  @BuiltValueField(wireName: r'diet')
  FoodPreferencesInDietEnum? get diet;
  // enum dietEnum {  omnivore,  pescatarian,  vegetarian,  vegan,  };

  @BuiltValueField(wireName: r'kosher')
  FoodPreferencesInKosherEnum? get kosher;
  // enum kosherEnum {  none,  kosher,  kosher_separate,  };

  @BuiltValueField(wireName: r'allergens')
  BuiltList<String>? get allergens;

  @BuiltValueField(wireName: r'hide_unsuitable')
  bool? get hideUnsuitable;

  FoodPreferencesIn._();

  factory FoodPreferencesIn([void updates(FoodPreferencesInBuilder b)]) = _$FoodPreferencesIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FoodPreferencesInBuilder b) => b
      ..diet = FoodPreferencesInDietEnum.valueOf('omnivore')
      ..kosher = FoodPreferencesInKosherEnum.valueOf('none')
      ..allergens = ListBuilder()
      ..hideUnsuitable = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<FoodPreferencesIn> get serializer => _$FoodPreferencesInSerializer();
}

class _$FoodPreferencesInSerializer implements PrimitiveSerializer<FoodPreferencesIn> {
  @override
  final Iterable<Type> types = const [FoodPreferencesIn, _$FoodPreferencesIn];

  @override
  final String wireName = r'FoodPreferencesIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FoodPreferencesIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.diet != null) {
      yield r'diet';
      yield serializers.serialize(
        object.diet,
        specifiedType: const FullType(FoodPreferencesInDietEnum),
      );
    }
    if (object.kosher != null) {
      yield r'kosher';
      yield serializers.serialize(
        object.kosher,
        specifiedType: const FullType(FoodPreferencesInKosherEnum),
      );
    }
    if (object.allergens != null) {
      yield r'allergens';
      yield serializers.serialize(
        object.allergens,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.hideUnsuitable != null) {
      yield r'hide_unsuitable';
      yield serializers.serialize(
        object.hideUnsuitable,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    FoodPreferencesIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FoodPreferencesInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'diet':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FoodPreferencesInDietEnum),
          ) as FoodPreferencesInDietEnum;
          result.diet = valueDes;
          break;
        case r'kosher':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FoodPreferencesInKosherEnum),
          ) as FoodPreferencesInKosherEnum;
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FoodPreferencesIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FoodPreferencesInBuilder();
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

class FoodPreferencesInDietEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'omnivore')
  static const FoodPreferencesInDietEnum omnivore = _$foodPreferencesInDietEnum_omnivore;
  @BuiltValueEnumConst(wireName: r'pescatarian')
  static const FoodPreferencesInDietEnum pescatarian = _$foodPreferencesInDietEnum_pescatarian;
  @BuiltValueEnumConst(wireName: r'vegetarian')
  static const FoodPreferencesInDietEnum vegetarian = _$foodPreferencesInDietEnum_vegetarian;
  @BuiltValueEnumConst(wireName: r'vegan')
  static const FoodPreferencesInDietEnum vegan = _$foodPreferencesInDietEnum_vegan;

  static Serializer<FoodPreferencesInDietEnum> get serializer => _$foodPreferencesInDietEnumSerializer;

  const FoodPreferencesInDietEnum._(String name): super(name);

  static BuiltSet<FoodPreferencesInDietEnum> get values => _$foodPreferencesInDietEnumValues;
  static FoodPreferencesInDietEnum valueOf(String name) => _$foodPreferencesInDietEnumValueOf(name);
}

class FoodPreferencesInKosherEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'none')
  static const FoodPreferencesInKosherEnum none = _$foodPreferencesInKosherEnum_none;
  @BuiltValueEnumConst(wireName: r'kosher')
  static const FoodPreferencesInKosherEnum kosher = _$foodPreferencesInKosherEnum_kosher;
  @BuiltValueEnumConst(wireName: r'kosher_separate')
  static const FoodPreferencesInKosherEnum kosherSeparate = _$foodPreferencesInKosherEnum_kosherSeparate;

  static Serializer<FoodPreferencesInKosherEnum> get serializer => _$foodPreferencesInKosherEnumSerializer;

  const FoodPreferencesInKosherEnum._(String name): super(name);

  static BuiltSet<FoodPreferencesInKosherEnum> get values => _$foodPreferencesInKosherEnumValues;
  static FoodPreferencesInKosherEnum valueOf(String name) => _$foodPreferencesInKosherEnumValueOf(name);
}

