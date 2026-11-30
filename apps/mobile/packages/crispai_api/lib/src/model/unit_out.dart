//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/unit_system.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/dimension.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'unit_out.g.dart';

/// UnitOut
///
/// Properties:
/// * [code] 
/// * [dimension] 
/// * [system] 
/// * [toBaseFactor] 
/// * [name] 
/// * [namePlural] 
/// * [aliases] 
@BuiltValue()
abstract class UnitOut implements Built<UnitOut, UnitOutBuilder> {
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'dimension')
  Dimension get dimension;
  // enum dimensionEnum {  mass,  volume,  count,  other,  };

  @BuiltValueField(wireName: r'system')
  UnitSystem get system;
  // enum systemEnum {  metric,  imperial,  both,  };

  @BuiltValueField(wireName: r'to_base_factor')
  String? get toBaseFactor;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'name_plural')
  String get namePlural;

  @BuiltValueField(wireName: r'aliases')
  BuiltList<String> get aliases;

  UnitOut._();

  factory UnitOut([void updates(UnitOutBuilder b)]) = _$UnitOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UnitOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UnitOut> get serializer => _$UnitOutSerializer();
}

class _$UnitOutSerializer implements PrimitiveSerializer<UnitOut> {
  @override
  final Iterable<Type> types = const [UnitOut, _$UnitOut];

  @override
  final String wireName = r'UnitOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UnitOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'dimension';
    yield serializers.serialize(
      object.dimension,
      specifiedType: const FullType(Dimension),
    );
    yield r'system';
    yield serializers.serialize(
      object.system,
      specifiedType: const FullType(UnitSystem),
    );
    yield r'to_base_factor';
    yield object.toBaseFactor == null ? null : serializers.serialize(
      object.toBaseFactor,
      specifiedType: const FullType.nullable(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'name_plural';
    yield serializers.serialize(
      object.namePlural,
      specifiedType: const FullType(String),
    );
    yield r'aliases';
    yield serializers.serialize(
      object.aliases,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    UnitOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UnitOutBuilder result,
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
        case r'dimension':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Dimension),
          ) as Dimension;
          result.dimension = valueDes;
          break;
        case r'system':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UnitSystem),
          ) as UnitSystem;
          result.system = valueDes;
          break;
        case r'to_base_factor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.toBaseFactor = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'name_plural':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.namePlural = valueDes;
          break;
        case r'aliases':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.aliases.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UnitOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UnitOutBuilder();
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

