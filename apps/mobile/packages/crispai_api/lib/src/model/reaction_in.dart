//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/reaction_emoji.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reaction_in.g.dart';

/// ReactionIn
///
/// Properties:
/// * [emoji] 
@BuiltValue()
abstract class ReactionIn implements Built<ReactionIn, ReactionInBuilder> {
  @BuiltValueField(wireName: r'emoji')
  ReactionEmoji get emoji;
  // enum emojiEnum {  heart,  yum,  fire,  clap,  laugh,  wow,  };

  ReactionIn._();

  factory ReactionIn([void updates(ReactionInBuilder b)]) = _$ReactionIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReactionInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReactionIn> get serializer => _$ReactionInSerializer();
}

class _$ReactionInSerializer implements PrimitiveSerializer<ReactionIn> {
  @override
  final Iterable<Type> types = const [ReactionIn, _$ReactionIn];

  @override
  final String wireName = r'ReactionIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReactionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'emoji';
    yield serializers.serialize(
      object.emoji,
      specifiedType: const FullType(ReactionEmoji),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReactionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReactionInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'emoji':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReactionEmoji),
          ) as ReactionEmoji;
          result.emoji = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReactionIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReactionInBuilder();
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

