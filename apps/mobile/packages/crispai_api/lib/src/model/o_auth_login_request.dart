//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:crispai_api/src/model/client_kind.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'o_auth_login_request.g.dart';

/// OAuthLoginRequest
///
/// Properties:
/// * [idToken] 
/// * [nonce] 
/// * [displayName] 
/// * [locale] - UI language.
/// * [client] 
@BuiltValue()
abstract class OAuthLoginRequest implements Built<OAuthLoginRequest, OAuthLoginRequestBuilder> {
  @BuiltValueField(wireName: r'id_token')
  String get idToken;

  @BuiltValueField(wireName: r'nonce')
  String? get nonce;

  @BuiltValueField(wireName: r'display_name')
  String? get displayName;

  /// UI language.
  @BuiltValueField(wireName: r'locale')
  String? get locale;

  @BuiltValueField(wireName: r'client')
  ClientKind? get client;
  // enum clientEnum {  web,  ios,  android,  admin,  };

  OAuthLoginRequest._();

  factory OAuthLoginRequest([void updates(OAuthLoginRequestBuilder b)]) = _$OAuthLoginRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OAuthLoginRequestBuilder b) => b
      ..locale = 'he'
      ..client = ClientKind.web;

  @BuiltValueSerializer(custom: true)
  static Serializer<OAuthLoginRequest> get serializer => _$OAuthLoginRequestSerializer();
}

class _$OAuthLoginRequestSerializer implements PrimitiveSerializer<OAuthLoginRequest> {
  @override
  final Iterable<Type> types = const [OAuthLoginRequest, _$OAuthLoginRequest];

  @override
  final String wireName = r'OAuthLoginRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OAuthLoginRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id_token';
    yield serializers.serialize(
      object.idToken,
      specifiedType: const FullType(String),
    );
    if (object.nonce != null) {
      yield r'nonce';
      yield serializers.serialize(
        object.nonce,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.displayName != null) {
      yield r'display_name';
      yield serializers.serialize(
        object.displayName,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.locale != null) {
      yield r'locale';
      yield serializers.serialize(
        object.locale,
        specifiedType: const FullType(String),
      );
    }
    if (object.client != null) {
      yield r'client';
      yield serializers.serialize(
        object.client,
        specifiedType: const FullType(ClientKind),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OAuthLoginRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OAuthLoginRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.idToken = valueDes;
          break;
        case r'nonce':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.nonce = valueDes;
          break;
        case r'display_name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.displayName = valueDes;
          break;
        case r'locale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.locale = valueDes;
          break;
        case r'client':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ClientKind),
          ) as ClientKind;
          result.client = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OAuthLoginRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OAuthLoginRequestBuilder();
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

