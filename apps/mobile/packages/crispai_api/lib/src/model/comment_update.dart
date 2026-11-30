//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'comment_update.g.dart';

/// CommentUpdate
///
/// Properties:
/// * [body] 
@BuiltValue()
abstract class CommentUpdate implements Built<CommentUpdate, CommentUpdateBuilder> {
  @BuiltValueField(wireName: r'body')
  String get body;

  CommentUpdate._();

  factory CommentUpdate([void updates(CommentUpdateBuilder b)]) = _$CommentUpdate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CommentUpdateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CommentUpdate> get serializer => _$CommentUpdateSerializer();
}

class _$CommentUpdateSerializer implements PrimitiveSerializer<CommentUpdate> {
  @override
  final Iterable<Type> types = const [CommentUpdate, _$CommentUpdate];

  @override
  final String wireName = r'CommentUpdate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CommentUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'body';
    yield serializers.serialize(
      object.body,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CommentUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CommentUpdateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'body':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.body = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CommentUpdate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CommentUpdateBuilder();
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

