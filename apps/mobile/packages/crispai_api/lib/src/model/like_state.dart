//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'like_state.g.dart';

/// LikeState
///
/// Properties:
/// * [liked] 
/// * [likeCount] 
@BuiltValue()
abstract class LikeState implements Built<LikeState, LikeStateBuilder> {
  @BuiltValueField(wireName: r'liked')
  bool get liked;

  @BuiltValueField(wireName: r'like_count')
  int get likeCount;

  LikeState._();

  factory LikeState([void updates(LikeStateBuilder b)]) = _$LikeState;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LikeStateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LikeState> get serializer => _$LikeStateSerializer();
}

class _$LikeStateSerializer implements PrimitiveSerializer<LikeState> {
  @override
  final Iterable<Type> types = const [LikeState, _$LikeState];

  @override
  final String wireName = r'LikeState';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LikeState object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'liked';
    yield serializers.serialize(
      object.liked,
      specifiedType: const FullType(bool),
    );
    yield r'like_count';
    yield serializers.serialize(
      object.likeCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    LikeState object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LikeStateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'liked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.liked = valueDes;
          break;
        case r'like_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.likeCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  LikeState deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LikeStateBuilder();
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

