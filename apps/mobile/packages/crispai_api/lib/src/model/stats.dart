//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'stats.g.dart';

/// Stats
///
/// Properties:
/// * [likes] 
/// * [saves] 
/// * [comments] 
/// * [cooked] 
/// * [forks] 
/// * [ratingAvg] 
/// * [ratingCount] 
@BuiltValue()
abstract class Stats implements Built<Stats, StatsBuilder> {
  @BuiltValueField(wireName: r'likes')
  int get likes;

  @BuiltValueField(wireName: r'saves')
  int get saves;

  @BuiltValueField(wireName: r'comments')
  int get comments;

  @BuiltValueField(wireName: r'cooked')
  int get cooked;

  @BuiltValueField(wireName: r'forks')
  int get forks;

  @BuiltValueField(wireName: r'rating_avg')
  String? get ratingAvg;

  @BuiltValueField(wireName: r'rating_count')
  int get ratingCount;

  Stats._();

  factory Stats([void updates(StatsBuilder b)]) = _$Stats;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(StatsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Stats> get serializer => _$StatsSerializer();
}

class _$StatsSerializer implements PrimitiveSerializer<Stats> {
  @override
  final Iterable<Type> types = const [Stats, _$Stats];

  @override
  final String wireName = r'Stats';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Stats object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'likes';
    yield serializers.serialize(
      object.likes,
      specifiedType: const FullType(int),
    );
    yield r'saves';
    yield serializers.serialize(
      object.saves,
      specifiedType: const FullType(int),
    );
    yield r'comments';
    yield serializers.serialize(
      object.comments,
      specifiedType: const FullType(int),
    );
    yield r'cooked';
    yield serializers.serialize(
      object.cooked,
      specifiedType: const FullType(int),
    );
    yield r'forks';
    yield serializers.serialize(
      object.forks,
      specifiedType: const FullType(int),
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
    Stats object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required StatsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'likes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.likes = valueDes;
          break;
        case r'saves':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.saves = valueDes;
          break;
        case r'comments':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.comments = valueDes;
          break;
        case r'cooked':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.cooked = valueDes;
          break;
        case r'forks':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.forks = valueDes;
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
  Stats deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = StatsBuilder();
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

