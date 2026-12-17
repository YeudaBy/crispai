//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/report_reason.dart';
import 'package:crispai_api/src/model/report_target.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_in.g.dart';

/// ReportIn
///
/// Properties:
/// * [targetType] 
/// * [targetId] 
/// * [reason] 
/// * [details] 
/// * [urgent] - Someone may get hurt, or it can't wait. Staff get an email about it.
@BuiltValue()
abstract class ReportIn implements Built<ReportIn, ReportInBuilder> {
  @BuiltValueField(wireName: r'target_type')
  ReportTarget get targetType;
  // enum targetTypeEnum {  recipe,  comment,  user,  cooked_post,  };

  @BuiltValueField(wireName: r'target_id')
  String get targetId;

  @BuiltValueField(wireName: r'reason')
  ReportReason get reason;
  // enum reasonEnum {  spam,  abuse,  copyright,  dangerous,  nsfw,  impersonation,  other,  };

  @BuiltValueField(wireName: r'details')
  String? get details;

  /// Someone may get hurt, or it can't wait. Staff get an email about it.
  @BuiltValueField(wireName: r'urgent')
  bool? get urgent;

  ReportIn._();

  factory ReportIn([void updates(ReportInBuilder b)]) = _$ReportIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportInBuilder b) => b
      ..urgent = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportIn> get serializer => _$ReportInSerializer();
}

class _$ReportInSerializer implements PrimitiveSerializer<ReportIn> {
  @override
  final Iterable<Type> types = const [ReportIn, _$ReportIn];

  @override
  final String wireName = r'ReportIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportIn object, {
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
      specifiedType: const FullType(ReportReason),
    );
    if (object.details != null) {
      yield r'details';
      yield serializers.serialize(
        object.details,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.urgent != null) {
      yield r'urgent';
      yield serializers.serialize(
        object.urgent,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportInBuilder result,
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
            specifiedType: const FullType(ReportReason),
          ) as ReportReason;
          result.reason = valueDes;
          break;
        case r'details':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.details = valueDes;
          break;
        case r'urgent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.urgent = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReportIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportInBuilder();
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

