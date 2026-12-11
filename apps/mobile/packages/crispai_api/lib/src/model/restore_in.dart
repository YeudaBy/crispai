//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/report_target.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'restore_in.g.dart';

/// RestoreIn
///
/// Properties:
/// * [targetType] 
/// * [targetId] 
/// * [reason] 
@BuiltValue()
abstract class RestoreIn implements Built<RestoreIn, RestoreInBuilder> {
  @BuiltValueField(wireName: r'target_type')
  ReportTarget get targetType;
  // enum targetTypeEnum {  recipe,  comment,  user,  cooked_post,  };

  @BuiltValueField(wireName: r'target_id')
  String get targetId;

  @BuiltValueField(wireName: r'reason')
  String get reason;

  RestoreIn._();

  factory RestoreIn([void updates(RestoreInBuilder b)]) = _$RestoreIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RestoreInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RestoreIn> get serializer => _$RestoreInSerializer();
}

class _$RestoreInSerializer implements PrimitiveSerializer<RestoreIn> {
  @override
  final Iterable<Type> types = const [RestoreIn, _$RestoreIn];

  @override
  final String wireName = r'RestoreIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RestoreIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'target_type';
    yield serializers.serialize(
      object.targetType,
      specifiedType: const FullType(ReportTarget),
    );
    yield r'target_id';
    yield serializers.serialize(
      object.targetId,
      specifiedType: const FullType(String),
    );
    yield r'reason';
    yield serializers.serialize(
      object.reason,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RestoreIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RestoreInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'target_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReportTarget),
          ) as ReportTarget;
          result.targetType = valueDes;
          break;
        case r'target_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.targetId = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.reason = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RestoreIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RestoreInBuilder();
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

