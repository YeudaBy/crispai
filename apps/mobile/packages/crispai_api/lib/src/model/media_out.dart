//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/media_kind.dart';
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/media_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'media_out.g.dart';

/// MediaOut
///
/// Properties:
/// * [id] 
/// * [kind] 
/// * [status] 
/// * [width] 
/// * [height] 
/// * [blurhash] 
/// * [altText] 
/// * [urls] - Variant name -> URL (thumb, md, lg) once ready. For a video these are its poster frame, and `video` is the clip itself.
/// * [durationMs] 
@BuiltValue()
abstract class MediaOut implements Built<MediaOut, MediaOutBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  MediaKind get kind;
  // enum kindEnum {  image,  video,  };

  @BuiltValueField(wireName: r'status')
  MediaStatus get status;
  // enum statusEnum {  pending,  processing,  ready,  failed,  rejected,  };

  @BuiltValueField(wireName: r'width')
  int? get width;

  @BuiltValueField(wireName: r'height')
  int? get height;

  @BuiltValueField(wireName: r'blurhash')
  String? get blurhash;

  @BuiltValueField(wireName: r'alt_text')
  String? get altText;

  /// Variant name -> URL (thumb, md, lg) once ready. For a video these are its poster frame, and `video` is the clip itself.
  @BuiltValueField(wireName: r'urls')
  BuiltMap<String, String> get urls;

  @BuiltValueField(wireName: r'duration_ms')
  int? get durationMs;

  MediaOut._();

  factory MediaOut([void updates(MediaOutBuilder b)]) = _$MediaOut;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MediaOutBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MediaOut> get serializer => _$MediaOutSerializer();
}

class _$MediaOutSerializer implements PrimitiveSerializer<MediaOut> {
  @override
  final Iterable<Type> types = const [MediaOut, _$MediaOut];

  @override
  final String wireName = r'MediaOut';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MediaOut object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(MediaKind),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(MediaStatus),
    );
    yield r'width';
    yield object.width == null ? null : serializers.serialize(
      object.width,
      specifiedType: const FullType.nullable(int),
    );
    yield r'height';
    yield object.height == null ? null : serializers.serialize(
      object.height,
      specifiedType: const FullType.nullable(int),
    );
    yield r'blurhash';
    yield object.blurhash == null ? null : serializers.serialize(
      object.blurhash,
      specifiedType: const FullType.nullable(String),
    );
    yield r'alt_text';
    yield object.altText == null ? null : serializers.serialize(
      object.altText,
      specifiedType: const FullType.nullable(String),
    );
    yield r'urls';
    yield serializers.serialize(
      object.urls,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
    );
    if (object.durationMs != null) {
      yield r'duration_ms';
      yield serializers.serialize(
        object.durationMs,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MediaOut object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MediaOutBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MediaKind),
          ) as MediaKind;
          result.kind = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MediaStatus),
          ) as MediaStatus;
          result.status = valueDes;
          break;
        case r'width':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.width = valueDes;
          break;
        case r'height':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.height = valueDes;
          break;
        case r'blurhash':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.blurhash = valueDes;
          break;
        case r'alt_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.altText = valueDes;
          break;
        case r'urls':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(String)]),
          ) as BuiltMap<String, String>;
          result.urls.replace(valueDes);
          break;
        case r'duration_ms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.durationMs = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MediaOut deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MediaOutBuilder();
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

