//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'dismiss_report_in.g.dart';

/// DismissReportIn
///
/// Properties:
/// * [note] 
@BuiltValue()
abstract class DismissReportIn implements Built<DismissReportIn, DismissReportInBuilder> {
  @BuiltValueField(wireName: r'note')
  String? get note;

  DismissReportIn._();

  factory DismissReportIn([void updates(DismissReportInBuilder b)]) = _$DismissReportIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DismissReportInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DismissReportIn> get serializer => _$DismissReportInSerializer();
}

class _$DismissReportInSerializer implements PrimitiveSerializer<DismissReportIn> {
  @override
  final Iterable<Type> types = const [DismissReportIn, _$DismissReportIn];

  @override
  final String wireName = r'DismissReportIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DismissReportIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    DismissReportIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DismissReportInBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DismissReportIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DismissReportInBuilder();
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

