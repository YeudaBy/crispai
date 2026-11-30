//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'relationship.g.dart';

/// Relationship
///
/// Properties:
/// * [following] - You follow this user.
/// * [followedBy] - This user follows you.
/// * [blocked] - You blocked this user.
@BuiltValue()
abstract class Relationship implements Built<Relationship, RelationshipBuilder> {
  /// You follow this user.
  @BuiltValueField(wireName: r'following')
  bool get following;

  /// This user follows you.
  @BuiltValueField(wireName: r'followed_by')
  bool get followedBy;

  /// You blocked this user.
  @BuiltValueField(wireName: r'blocked')
  bool get blocked;

  Relationship._();

  factory Relationship([void updates(RelationshipBuilder b)]) = _$Relationship;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RelationshipBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Relationship> get serializer => _$RelationshipSerializer();
}

class _$RelationshipSerializer implements PrimitiveSerializer<Relationship> {
  @override
  final Iterable<Type> types = const [Relationship, _$Relationship];

  @override
  final String wireName = r'Relationship';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Relationship object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'following';
    yield serializers.serialize(
      object.following,
      specifiedType: const FullType(bool),
    );
    yield r'followed_by';
    yield serializers.serialize(
      object.followedBy,
      specifiedType: const FullType(bool),
    );
    yield r'blocked';
    yield serializers.serialize(
      object.blocked,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Relationship object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RelationshipBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'following':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.following = valueDes;
          break;
        case r'followed_by':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.followedBy = valueDes;
          break;
        case r'blocked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.blocked = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Relationship deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RelationshipBuilder();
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

