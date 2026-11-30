//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'rating_in.g.dart';

/// RatingIn
///
/// Properties:
/// * [stars] 
@BuiltValue()
abstract class RatingIn implements Built<RatingIn, RatingInBuilder> {
  @BuiltValueField(wireName: r'stars')
  int get stars;

  RatingIn._();

  factory RatingIn([void updates(RatingInBuilder b)]) = _$RatingIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RatingInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RatingIn> get serializer => _$RatingInSerializer();
}

class _$RatingInSerializer implements PrimitiveSerializer<RatingIn> {
  @override
  final Iterable<Type> types = const [RatingIn, _$RatingIn];

  @override
  final String wireName = r'RatingIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RatingIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'stars';
    yield serializers.serialize(
      object.stars,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RatingIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RatingInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'stars':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.stars = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RatingIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RatingInBuilder();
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

