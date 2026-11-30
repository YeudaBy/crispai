//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'rating_state.g.dart';

/// RatingState
///
/// Properties:
/// * [rating] 
/// * [ratingAvg] 
/// * [ratingCount] 
@BuiltValue()
abstract class RatingState implements Built<RatingState, RatingStateBuilder> {
  @BuiltValueField(wireName: r'rating')
  int? get rating;

  @BuiltValueField(wireName: r'rating_avg')
  String? get ratingAvg;

  @BuiltValueField(wireName: r'rating_count')
  int get ratingCount;

  RatingState._();

  factory RatingState([void updates(RatingStateBuilder b)]) = _$RatingState;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RatingStateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RatingState> get serializer => _$RatingStateSerializer();
}

class _$RatingStateSerializer implements PrimitiveSerializer<RatingState> {
  @override
  final Iterable<Type> types = const [RatingState, _$RatingState];

  @override
  final String wireName = r'RatingState';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RatingState object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'rating';
    yield object.rating == null ? null : serializers.serialize(
      object.rating,
      specifiedType: const FullType.nullable(int),
    );
    yield r'rating_avg';
    yield object.ratingAvg == null ? null : serializers.serialize(
      object.ratingAvg,
      specifiedType: const FullType.nullable(String),
    );
    yield r'rating_count';
    yield serializers.serialize(
      object.ratingCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RatingState object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RatingStateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'rating':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.rating = valueDes;
          break;
        case r'rating_avg':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.ratingAvg = valueDes;
          break;
        case r'rating_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.ratingCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RatingState deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RatingStateBuilder();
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

