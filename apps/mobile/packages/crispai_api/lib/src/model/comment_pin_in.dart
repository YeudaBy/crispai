//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'comment_pin_in.g.dart';

/// CommentPinIn
///
/// Properties:
/// * [pinned] 
@BuiltValue()
abstract class CommentPinIn implements Built<CommentPinIn, CommentPinInBuilder> {
  @BuiltValueField(wireName: r'pinned')
  bool get pinned;

  CommentPinIn._();

  factory CommentPinIn([void updates(CommentPinInBuilder b)]) = _$CommentPinIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CommentPinInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CommentPinIn> get serializer => _$CommentPinInSerializer();
}

class _$CommentPinInSerializer implements PrimitiveSerializer<CommentPinIn> {
  @override
  final Iterable<Type> types = const [CommentPinIn, _$CommentPinIn];

  @override
  final String wireName = r'CommentPinIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CommentPinIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'pinned';
    yield serializers.serialize(
      object.pinned,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CommentPinIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CommentPinInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'pinned':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.pinned = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CommentPinIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CommentPinInBuilder();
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

