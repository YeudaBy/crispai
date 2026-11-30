//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/check_status.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'readiness.g.dart';

/// Readiness
///
/// Properties:
/// * [status] - `ok` only if every dependency check passed.
/// * [checks] - Result per dependency.
@BuiltValue()
abstract class Readiness implements Built<Readiness, ReadinessBuilder> {
  /// `ok` only if every dependency check passed.
  @BuiltValueField(wireName: r'status')
  CheckStatus get status;
  // enum statusEnum {  ok,  fail,  };

  /// Result per dependency.
  @BuiltValueField(wireName: r'checks')
  BuiltMap<String, CheckStatus> get checks;

  Readiness._();

  factory Readiness([void updates(ReadinessBuilder b)]) = _$Readiness;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReadinessBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Readiness> get serializer => _$ReadinessSerializer();
}

class _$ReadinessSerializer implements PrimitiveSerializer<Readiness> {
  @override
  final Iterable<Type> types = const [Readiness, _$Readiness];

  @override
  final String wireName = r'Readiness';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Readiness object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(CheckStatus),
    );
    yield r'checks';
    yield serializers.serialize(
      object.checks,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(CheckStatus)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Readiness object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReadinessBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CheckStatus),
          ) as CheckStatus;
          result.status = valueDes;
          break;
        case r'checks':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(CheckStatus)]),
          ) as BuiltMap<String, CheckStatus>;
          result.checks.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Readiness deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReadinessBuilder();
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

