//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/verification_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'verification_request_in.g.dart';

/// VerificationRequestIn
///
/// Properties:
/// * [kind] - `chef` for professional work (restaurant, cooking school, a published book or press); `creator` for a cook with an audience on another network.
/// * [links] - Public pages that show who you are. For `creator`, include the social profile whose bio will carry `proof_code`.
/// * [statement] 
@BuiltValue()
abstract class VerificationRequestIn implements Built<VerificationRequestIn, VerificationRequestInBuilder> {
  /// `chef` for professional work (restaurant, cooking school, a published book or press); `creator` for a cook with an audience on another network.
  @BuiltValueField(wireName: r'kind')
  VerificationKind get kind;
  // enum kindEnum {  chef,  creator,  };

  /// Public pages that show who you are. For `creator`, include the social profile whose bio will carry `proof_code`.
  @BuiltValueField(wireName: r'links')
  BuiltList<String> get links;

  @BuiltValueField(wireName: r'statement')
  String? get statement;

  VerificationRequestIn._();

  factory VerificationRequestIn([void updates(VerificationRequestInBuilder b)]) = _$VerificationRequestIn;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(VerificationRequestInBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<VerificationRequestIn> get serializer => _$VerificationRequestInSerializer();
}

class _$VerificationRequestInSerializer implements PrimitiveSerializer<VerificationRequestIn> {
  @override
  final Iterable<Type> types = const [VerificationRequestIn, _$VerificationRequestIn];

  @override
  final String wireName = r'VerificationRequestIn';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    VerificationRequestIn object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(VerificationKind),
    );
    yield r'links';
    yield serializers.serialize(
      object.links,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    if (object.statement != null) {
      yield r'statement';
      yield serializers.serialize(
        object.statement,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    VerificationRequestIn object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required VerificationRequestInBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(VerificationKind),
          ) as VerificationKind;
          result.kind = valueDes;
          break;
        case r'links':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.links.replace(valueDes);
          break;
        case r'statement':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.statement = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  VerificationRequestIn deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = VerificationRequestInBuilder();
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

