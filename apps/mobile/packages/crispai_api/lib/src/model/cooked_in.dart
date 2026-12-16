//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'cooked_in.g.dart';

/// CookedIn
///
/// Properties:
/// * [note] 
/// * [mediaId] 
/// * [mediaIds] - Up to 4 processed images you uploaded, in order.
/// * [stars] 
@BuiltValue()
abstract class CookedIn implements Built<CookedIn, CookedInBuilder> {
  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'media_id')
  String? get mediaId;

  /// Up to 4 processed images you uploaded, in order.
  @BuiltValueField(wireName: r'media_ids')
  BuiltList<String>? get mediaIds;

  @BuiltValueField(wireName: r'stars')
  int? get stars;

  CookedIn._();

  factory CookedIn([void updates(CookedInBuilder b)]) = _$CookedIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CookedInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CookedIn> get serializer => _$CookedInSerializer();
}

class _$CookedInSerializer implements PrimitiveSerializer<CookedIn> {
  @override
  final Iterable<Type> types = const [CookedIn, _$CookedIn];

  @override
  final String wireName = r'CookedIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CookedIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.mediaId != null) {
      yield r'media_id';
      yield serializers.serialize(
        object.mediaId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.mediaIds != null) {
      yield r'media_ids';
      yield serializers.serialize(
        object.mediaIds,
        specifiedType: const FullType(BuiltList, [FullType(String)]),
      );
    }
    if (object.stars != null) {
      yield r'stars';
      yield serializers.serialize(
        object.stars,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    CookedIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CookedInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'media_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.mediaId = valueDes;
          break;
        case r'media_ids':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.mediaIds.replace(valueDes);
          break;
        case r'stars':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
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
  CookedIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CookedInBuilder();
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

