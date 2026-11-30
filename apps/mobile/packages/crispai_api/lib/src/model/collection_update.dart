//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/collection_visibility.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'collection_update.g.dart';

/// CollectionUpdate
///
/// Properties:
/// * [name] 
/// * [description] 
/// * [visibility] 
@BuiltValue()
abstract class CollectionUpdate implements Built<CollectionUpdate, CollectionUpdateBuilder> {
  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'description')
  String? get description;

  @BuiltValueField(wireName: r'visibility')
  CollectionVisibility? get visibility;
  // enum visibilityEnum {  private,  public,  };

  CollectionUpdate._();

  factory CollectionUpdate([void updates(CollectionUpdateBuilder b)]) = _$CollectionUpdate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CollectionUpdateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CollectionUpdate> get serializer => _$CollectionUpdateSerializer();
}

class _$CollectionUpdateSerializer implements PrimitiveSerializer<CollectionUpdate> {
  @override
  final Iterable<Type> types = const [CollectionUpdate, _$CollectionUpdate];

  @override
  final String wireName = r'CollectionUpdate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CollectionUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType.nullable(String),
      );
    }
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
        specifiedType: const FullType.nullable(CollectionVisibility),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CollectionUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CollectionUpdateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
            specifiedType: const FullType.nullable(CollectionVisibility),
          ) as CollectionVisibility?;
          if (valueDes == null) continue;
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
  CollectionUpdate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CollectionUpdateBuilder();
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

