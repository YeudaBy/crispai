//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/collection_visibility.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'collection_in.g.dart';

/// CollectionIn
///
/// Properties:
/// * [name] 
/// * [description] 
/// * [visibility] 
@BuiltValue()
abstract class CollectionIn implements Built<CollectionIn, CollectionInBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'description')
  String? get description;

  @BuiltValueField(wireName: r'visibility')
  CollectionVisibility? get visibility;
  // enum visibilityEnum {  private,  public,  };

  CollectionIn._();

  factory CollectionIn([void updates(CollectionInBuilder b)]) = _$CollectionIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CollectionInBuilder b) => b
      ..visibility = CollectionVisibility.private;

  @BuiltValueSerializer(custom: true)
  static Serializer<CollectionIn> get serializer => _$CollectionInSerializer();
}

class _$CollectionInSerializer implements PrimitiveSerializer<CollectionIn> {
  @override
  final Iterable<Type> types = const [CollectionIn, _$CollectionIn];

  @override
  final String wireName = r'CollectionIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CollectionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.description != null) {
      yield r'description';
      yield serializers.serialize(
        object.description,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.visibility != null) {
      yield r'visibility';
      yield serializers.serialize(
        object.visibility,
        specifiedType: const FullType(CollectionVisibility),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CollectionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CollectionInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.description = valueDes;
          break;
        case r'visibility':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CollectionVisibility),
          ) as CollectionVisibility;
          result.visibility = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CollectionIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CollectionInBuilder();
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

