//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/resolve_action.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'resolve_report_in.g.dart';

/// ResolveReportIn
///
/// Properties:
/// * [action] - `hide` hides the content from everyone but its author and staff. Users cannot be hidden.
/// * [note] - Why. Kept with the report and in the audit log.
@BuiltValue()
abstract class ResolveReportIn implements Built<ResolveReportIn, ResolveReportInBuilder> {
  /// `hide` hides the content from everyone but its author and staff. Users cannot be hidden.
  @BuiltValueField(wireName: r'action')
  ResolveAction get action;
  // enum actionEnum {  hide,  none,  };

  /// Why. Kept with the report and in the audit log.
  @BuiltValueField(wireName: r'note')
  String get note;

  ResolveReportIn._();

  factory ResolveReportIn([void updates(ResolveReportInBuilder b)]) = _$ResolveReportIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ResolveReportInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ResolveReportIn> get serializer => _$ResolveReportInSerializer();
}

class _$ResolveReportInSerializer implements PrimitiveSerializer<ResolveReportIn> {
  @override
  final Iterable<Type> types = const [ResolveReportIn, _$ResolveReportIn];

  @override
  final String wireName = r'ResolveReportIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ResolveReportIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'action';
    yield serializers.serialize(
      object.action,
      specifiedType: const FullType(ResolveAction),
    );
    yield r'note';
    yield serializers.serialize(
      object.note,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ResolveReportIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ResolveReportInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'action':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ResolveAction),
          ) as ResolveAction;
          result.action = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.note = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ResolveReportIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ResolveReportInBuilder();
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

