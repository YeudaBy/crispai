//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reject_suggestion_in.g.dart';

/// RejectSuggestionIn
///
/// Properties:
/// * [mergeIntoId] 
@BuiltValue()
abstract class RejectSuggestionIn implements Built<RejectSuggestionIn, RejectSuggestionInBuilder> {
  @BuiltValueField(wireName: r'merge_into_id')
  String? get mergeIntoId;

  RejectSuggestionIn._();

  factory RejectSuggestionIn([void updates(RejectSuggestionInBuilder b)]) = _$RejectSuggestionIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RejectSuggestionInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RejectSuggestionIn> get serializer => _$RejectSuggestionInSerializer();
}

class _$RejectSuggestionInSerializer implements PrimitiveSerializer<RejectSuggestionIn> {
  @override
  final Iterable<Type> types = const [RejectSuggestionIn, _$RejectSuggestionIn];

  @override
  final String wireName = r'RejectSuggestionIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RejectSuggestionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.mergeIntoId != null) {
      yield r'merge_into_id';
      yield serializers.serialize(
        object.mergeIntoId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    RejectSuggestionIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RejectSuggestionInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'merge_into_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.mergeIntoId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RejectSuggestionIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RejectSuggestionInBuilder();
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

