//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/reaction_emoji.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/reaction_count.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reaction_summary.g.dart';

/// Who reacted how. `heart` ❤️, `yum` 😋, `fire` 🔥, `clap` 👏, `laugh` 😂, `wow` 😮.
///
/// Properties:
/// * [counts] - Only emoji someone chose, the most chosen first.
/// * [mine] 
@BuiltValue()
abstract class ReactionSummary implements Built<ReactionSummary, ReactionSummaryBuilder> {
  /// Only emoji someone chose, the most chosen first.
  @BuiltValueField(wireName: r'counts')
  BuiltList<ReactionCount>? get counts;

  @BuiltValueField(wireName: r'mine')
  ReactionEmoji? get mine;
  // enum mineEnum {  heart,  yum,  fire,  clap,  laugh,  wow,  };

  ReactionSummary._();

  factory ReactionSummary([void updates(ReactionSummaryBuilder b)]) = _$ReactionSummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReactionSummaryBuilder b) => b
      ..counts = ListBuilder();

  @BuiltValueSerializer(custom: true)
  static Serializer<ReactionSummary> get serializer => _$ReactionSummarySerializer();
}

class _$ReactionSummarySerializer implements PrimitiveSerializer<ReactionSummary> {
  @override
  final Iterable<Type> types = const [ReactionSummary, _$ReactionSummary];

  @override
  final String wireName = r'ReactionSummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReactionSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.counts != null) {
      yield r'counts';
      yield serializers.serialize(
        object.counts,
        specifiedType: const FullType(BuiltList, [FullType(ReactionCount)]),
      );
    }
    if (object.mine != null) {
      yield r'mine';
      yield serializers.serialize(
        object.mine,
        specifiedType: const FullType.nullable(ReactionEmoji),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ReactionSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReactionSummaryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'counts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ReactionCount)]),
          ) as BuiltList<ReactionCount>;
          result.counts.replace(valueDes);
          break;
        case r'mine':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ReactionEmoji),
          ) as ReactionEmoji?;
          if (valueDes == null) continue;
          result.mine = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReactionSummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReactionSummaryBuilder();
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

