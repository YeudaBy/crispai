//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'food_facts.g.dart';

/// What the recipe's catalog-linked ingredients contain. Lines not linked to the catalog add nothing, so treat this as a guide, not a guarantee.
///
/// Properties:
/// * [allergens] - Allergen codes from /v1/taxonomy/allergens.
/// * [dietLevel] 
/// * [kosherClass] 
@BuiltValue()
abstract class FoodFacts implements Built<FoodFacts, FoodFactsBuilder> {
  /// Allergen codes from /v1/taxonomy/allergens.
  @BuiltValueField(wireName: r'allergens')
  BuiltList<String>? get allergens;

  @BuiltValueField(wireName: r'diet_level')
  FoodFactsDietLevelEnum? get dietLevel;
  // enum dietLevelEnum {  vegan,  vegetarian,  pescatarian,  omnivore,  };

  @BuiltValueField(wireName: r'kosher_class')
  FoodFactsKosherClassEnum? get kosherClass;
  // enum kosherClassEnum {  parve,  dairy,  meat,  meat_and_dairy,  not_kosher,  };

  FoodFacts._();

  factory FoodFacts([void updates(FoodFactsBuilder b)]) = _$FoodFacts;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FoodFactsBuilder b) => b
      ..allergens = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<FoodFacts> get serializer => _$FoodFactsSerializer();
}

class _$FoodFactsSerializer implements PrimitiveSerializer<FoodFacts> {
  @override
  final Iterable<Type> types = const [FoodFacts, _$FoodFacts];

  @override
  final String wireName = r'FoodFacts';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FoodFacts object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.allergens != null) {
      yield r'allergens';
      yield serializers.serialize(
        object.allergens,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.dietLevel != null) {
      yield r'diet_level';
      yield serializers.serialize(
        object.dietLevel,
        specifiedType: const FullType.nullable(FoodFactsDietLevelEnum),
      );
    }
    if (object.kosherClass != null) {
      yield r'kosher_class';
      yield serializers.serialize(
        object.kosherClass,
        specifiedType: const FullType.nullable(FoodFactsKosherClassEnum),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    FoodFacts object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FoodFactsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'allergens':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.allergens.replace(valueDes);
          break;
        case r'diet_level':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(FoodFactsDietLevelEnum),
          ) as FoodFactsDietLevelEnum?;
          if (valueDes == null) continue;
          result.dietLevel = valueDes;
          break;
        case r'kosher_class':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(FoodFactsKosherClassEnum),
          ) as FoodFactsKosherClassEnum?;
          if (valueDes == null) continue;
          result.kosherClass = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FoodFacts deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FoodFactsBuilder();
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

class FoodFactsDietLevelEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'vegan')
  static const FoodFactsDietLevelEnum vegan = _$foodFactsDietLevelEnum_vegan;
  @BuiltValueEnumConst(wireName: r'vegetarian')
  static const FoodFactsDietLevelEnum vegetarian = _$foodFactsDietLevelEnum_vegetarian;
  @BuiltValueEnumConst(wireName: r'pescatarian')
  static const FoodFactsDietLevelEnum pescatarian = _$foodFactsDietLevelEnum_pescatarian;
  @BuiltValueEnumConst(wireName: r'omnivore')
  static const FoodFactsDietLevelEnum omnivore = _$foodFactsDietLevelEnum_omnivore;

  static Serializer<FoodFactsDietLevelEnum> get serializer => _$foodFactsDietLevelEnumSerializer;

  const FoodFactsDietLevelEnum._(String name): super(name);

  static BuiltSet<FoodFactsDietLevelEnum> get values => _$foodFactsDietLevelEnumValues;
  static FoodFactsDietLevelEnum valueOf(String name) => _$foodFactsDietLevelEnumValueOf(name);
}

class FoodFactsKosherClassEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'parve')
  static const FoodFactsKosherClassEnum parve = _$foodFactsKosherClassEnum_parve;
  @BuiltValueEnumConst(wireName: r'dairy')
  static const FoodFactsKosherClassEnum dairy = _$foodFactsKosherClassEnum_dairy;
  @BuiltValueEnumConst(wireName: r'meat')
  static const FoodFactsKosherClassEnum meat = _$foodFactsKosherClassEnum_meat;
  @BuiltValueEnumConst(wireName: r'meat_and_dairy')
  static const FoodFactsKosherClassEnum meatAndDairy = _$foodFactsKosherClassEnum_meatAndDairy;
  @BuiltValueEnumConst(wireName: r'not_kosher')
  static const FoodFactsKosherClassEnum notKosher = _$foodFactsKosherClassEnum_notKosher;

  static Serializer<FoodFactsKosherClassEnum> get serializer => _$foodFactsKosherClassEnumSerializer;

  const FoodFactsKosherClassEnum._(String name): super(name);

  static BuiltSet<FoodFactsKosherClassEnum> get values => _$foodFactsKosherClassEnumValues;
  static FoodFactsKosherClassEnum valueOf(String name) => _$foodFactsKosherClassEnumValueOf(name);
}

