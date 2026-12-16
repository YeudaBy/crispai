//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'allergen_info.g.dart';

/// AllergenInfo
///
/// Properties:
/// * [code] 
/// * [name] 
/// * [kind] - allergen = on the food-label list; sensitivity = something else people avoid (favism).
@BuiltValue()
abstract class AllergenInfo implements Built<AllergenInfo, AllergenInfoBuilder> {
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'name')
  String get name;

  /// allergen = on the food-label list; sensitivity = something else people avoid (favism).
  @BuiltValueField(wireName: r'kind')
  AllergenInfoKindEnum get kind;
  // enum kindEnum {  allergen,  sensitivity,  };

  AllergenInfo._();

  factory AllergenInfo([void updates(AllergenInfoBuilder b)]) = _$AllergenInfo;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AllergenInfoBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AllergenInfo> get serializer => _$AllergenInfoSerializer();
}

class _$AllergenInfoSerializer implements PrimitiveSerializer<AllergenInfo> {
  @override
  final Iterable<Type> types = const [AllergenInfo, _$AllergenInfo];

  @override
  final String wireName = r'AllergenInfo';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AllergenInfo object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(AllergenInfoKindEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AllergenInfo object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AllergenInfoBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AllergenInfoKindEnum),
          ) as AllergenInfoKindEnum;
          result.kind = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AllergenInfo deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AllergenInfoBuilder();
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

class AllergenInfoKindEnum extends EnumClass {

  /// allergen = on the food-label list; sensitivity = something else people avoid (favism).
  @BuiltValueEnumConst(wireName: r'allergen')
  static const AllergenInfoKindEnum allergen = _$allergenInfoKindEnum_allergen;
  /// allergen = on the food-label list; sensitivity = something else people avoid (favism).
  @BuiltValueEnumConst(wireName: r'sensitivity')
  static const AllergenInfoKindEnum sensitivity = _$allergenInfoKindEnum_sensitivity;

  static Serializer<AllergenInfoKindEnum> get serializer => _$allergenInfoKindEnumSerializer;

  const AllergenInfoKindEnum._(String name): super(name);

  static BuiltSet<AllergenInfoKindEnum> get values => _$allergenInfoKindEnumValues;
  static AllergenInfoKindEnum valueOf(String name) => _$allergenInfoKindEnumValueOf(name);
}

