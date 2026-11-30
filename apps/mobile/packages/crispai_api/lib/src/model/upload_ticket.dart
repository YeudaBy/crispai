//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/upload_instructions.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'upload_ticket.g.dart';

/// UploadTicket
///
/// Properties:
/// * [mediaId] 
/// * [upload] 
@BuiltValue()
abstract class UploadTicket implements Built<UploadTicket, UploadTicketBuilder> {
  @BuiltValueField(wireName: r'media_id')
  String get mediaId;

  @BuiltValueField(wireName: r'upload')
  UploadInstructions get upload;

  UploadTicket._();

  factory UploadTicket([void updates(UploadTicketBuilder b)]) = _$UploadTicket;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(UploadTicketBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<UploadTicket> get serializer => _$UploadTicketSerializer();
}

class _$UploadTicketSerializer implements PrimitiveSerializer<UploadTicket> {
  @override
  final Iterable<Type> types = const [UploadTicket, _$UploadTicket];

  @override
  final String wireName = r'UploadTicket';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    UploadTicket object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'media_id';
    yield serializers.serialize(
      object.mediaId,
      specifiedType: const FullType(String),
    );
    yield r'upload';
    yield serializers.serialize(
      object.upload,
      specifiedType: const FullType(UploadInstructions),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    UploadTicket object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required UploadTicketBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'media_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.mediaId = valueDes;
          break;
        case r'upload':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(UploadInstructions),
          ) as UploadInstructions;
          result.upload.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  UploadTicket deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = UploadTicketBuilder();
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

