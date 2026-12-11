//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'totp_setup.g.dart';

/// TotpSetup
///
/// Properties:
/// * [secret] - Base32 key to type into the app. Shown only now.
/// * [otpauthUri] - otpauth:// link for a QR code or a tap on the phone.
@BuiltValue()
abstract class TotpSetup implements Built<TotpSetup, TotpSetupBuilder> {
  /// Base32 key to type into the app. Shown only now.
  @BuiltValueField(wireName: r'secret')
  String get secret;

  /// otpauth:// link for a QR code or a tap on the phone.
  @BuiltValueField(wireName: r'otpauth_uri')
  String get otpauthUri;

  TotpSetup._();

  factory TotpSetup([void updates(TotpSetupBuilder b)]) = _$TotpSetup;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TotpSetupBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TotpSetup> get serializer => _$TotpSetupSerializer();
}

class _$TotpSetupSerializer implements PrimitiveSerializer<TotpSetup> {
  @override
  final Iterable<Type> types = const [TotpSetup, _$TotpSetup];

  @override
  final String wireName = r'TotpSetup';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TotpSetup object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'secret';
    yield serializers.serialize(
      object.secret,
      specifiedType: const FullType(String),
    );
    yield r'otpauth_uri';
    yield serializers.serialize(
      object.otpauthUri,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TotpSetup object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TotpSetupBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'secret':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.secret = valueDes;
          break;
        case r'otpauth_uri':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.otpauthUri = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TotpSetup deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TotpSetupBuilder();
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

