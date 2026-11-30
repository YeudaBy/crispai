//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'upload_instructions.g.dart';

/// UploadInstructions
///
/// Properties:
/// * [method] 
/// * [url] 
/// * [headers] - Send these headers with the upload.
/// * [expiresAt] 
@BuiltValue()
abstract class UploadInstructions implements Built<UploadInstructions, UploadInstructionsBuilder> {
  @BuiltValueField(wireName: r'method')
  UploadInstructionsMethodEnum get method;
  // enum methodEnum {  PUT,  };

  @BuiltValueField(wireName: r'url')
  String get url;

  /// Send these headers with the upload.
  @BuiltValueField(wireName: r'headers')
  BuiltMap<String, String> get headers;

  @BuiltValueField(wireName: r'expires_at')
  DateTime get expiresAt;

  UploadInstructions._();

  factory UploadInstructions([void updates(UploadInstructionsBuilder b)]) = _$UploadInstructions;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UploadInstructionsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UploadInstructions> get serializer => _$UploadInstructionsSerializer();
}

class _$UploadInstructionsSerializer implements PrimitiveSerializer<UploadInstructions> {
  @override
  final Iterable<Type> types = const [UploadInstructions, _$UploadInstructions];

  @override
  final String wireName = r'UploadInstructions';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UploadInstructions object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'method';
    yield serializers.serialize(
      object.method,
      specifiedType: const FullType(UploadInstructionsMethodEnum),
    );
    yield r'url';
    yield serializers.serialize(
      object.url,
      specifiedType: const FullType(String),
    );
    yield r'headers';
    yield serializers.serialize(
      object.headers,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
    );
    yield r'expires_at';
    yield serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    UploadInstructions object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UploadInstructionsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'method':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UploadInstructionsMethodEnum),
          ) as UploadInstructionsMethodEnum;
          result.method = valueDes;
          break;
        case r'url':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.url = valueDes;
          break;
        case r'headers':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
          ) as BuiltMap<String, String>;
          result.headers.replace(valueDes);
          break;
        case r'expires_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.expiresAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UploadInstructions deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UploadInstructionsBuilder();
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

class UploadInstructionsMethodEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'PUT')
  static const UploadInstructionsMethodEnum PUT = _$uploadInstructionsMethodEnum_PUT;

  static Serializer<UploadInstructionsMethodEnum> get serializer => _$uploadInstructionsMethodEnumSerializer;

  const UploadInstructionsMethodEnum._(String name): super(name);

  static BuiltSet<UploadInstructionsMethodEnum> get values => _$uploadInstructionsMethodEnumValues;
  static UploadInstructionsMethodEnum valueOf(String name) => _$uploadInstructionsMethodEnumValueOf(name);
}

