//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'upload_request.g.dart';

/// UploadRequest
///
/// Properties:
/// * [contentType] 
/// * [size] - Exact file size in bytes.
/// * [altText] 
@BuiltValue()
abstract class UploadRequest implements Built<UploadRequest, UploadRequestBuilder> {
  @BuiltValueField(wireName: r'content_type')
  UploadRequestContentTypeEnum get contentType;
  // enum contentTypeEnum {  image/jpeg,  image/png,  image/webp,  video/mp4,  video/quicktime,  video/webm,  };

  /// Exact file size in bytes.
  @BuiltValueField(wireName: r'size')
  int get size;

  @BuiltValueField(wireName: r'alt_text')
  String? get altText;

  UploadRequest._();

  factory UploadRequest([void updates(UploadRequestBuilder b)]) = _$UploadRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UploadRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UploadRequest> get serializer => _$UploadRequestSerializer();
}

class _$UploadRequestSerializer implements PrimitiveSerializer<UploadRequest> {
  @override
  final Iterable<Type> types = const [UploadRequest, _$UploadRequest];

  @override
  final String wireName = r'UploadRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UploadRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'content_type';
    yield serializers.serialize(
      object.contentType,
      specifiedType: const FullType(UploadRequestContentTypeEnum),
    );
    yield r'size';
    yield serializers.serialize(
      object.size,
      specifiedType: const FullType(int),
    );
    if (object.altText != null) {
      yield r'alt_text';
      yield serializers.serialize(
        object.altText,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    UploadRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UploadRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'content_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UploadRequestContentTypeEnum),
          ) as UploadRequestContentTypeEnum;
          result.contentType = valueDes;
          break;
        case r'size':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.size = valueDes;
          break;
        case r'alt_text':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.altText = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UploadRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UploadRequestBuilder();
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

class UploadRequestContentTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'image/jpeg')
  static const UploadRequestContentTypeEnum imageSlashJpeg = _$uploadRequestContentTypeEnum_imageSlashJpeg;
  @BuiltValueEnumConst(wireName: r'image/png')
  static const UploadRequestContentTypeEnum imageSlashPng = _$uploadRequestContentTypeEnum_imageSlashPng;
  @BuiltValueEnumConst(wireName: r'image/webp')
  static const UploadRequestContentTypeEnum imageSlashWebp = _$uploadRequestContentTypeEnum_imageSlashWebp;
  @BuiltValueEnumConst(wireName: r'video/mp4')
  static const UploadRequestContentTypeEnum videoSlashMp4 = _$uploadRequestContentTypeEnum_videoSlashMp4;
  @BuiltValueEnumConst(wireName: r'video/quicktime')
  static const UploadRequestContentTypeEnum videoSlashQuicktime = _$uploadRequestContentTypeEnum_videoSlashQuicktime;
  @BuiltValueEnumConst(wireName: r'video/webm')
  static const UploadRequestContentTypeEnum videoSlashWebm = _$uploadRequestContentTypeEnum_videoSlashWebm;

  static Serializer<UploadRequestContentTypeEnum> get serializer => _$uploadRequestContentTypeEnumSerializer;

  const UploadRequestContentTypeEnum._(String name): super(name);

  static BuiltSet<UploadRequestContentTypeEnum> get values => _$uploadRequestContentTypeEnumValues;
  static UploadRequestContentTypeEnum valueOf(String name) => _$uploadRequestContentTypeEnumValueOf(name);
}

