//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:crispai_api/src/model/me.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'auth_result.g.dart';

/// AuthResult
///
/// Properties:
/// * [tokenType] 
/// * [accessToken] 
/// * [expiresIn] - Access token lifetime in seconds.
/// * [refreshToken] - Single-use: each refresh returns a new one.
/// * [refreshExpiresAt] 
/// * [user] 
/// * [isNewUser] 
@BuiltValue()
abstract class AuthResult implements Built<AuthResult, AuthResultBuilder> {
  @BuiltValueField(wireName: r'token_type')
  AuthResultTokenTypeEnum? get tokenType;
  // enum tokenTypeEnum {  bearer,  };

  @BuiltValueField(wireName: r'access_token')
  String get accessToken;

  /// Access token lifetime in seconds.
  @BuiltValueField(wireName: r'expires_in')
  int get expiresIn;

  /// Single-use: each refresh returns a new one.
  @BuiltValueField(wireName: r'refresh_token')
  String get refreshToken;

  @BuiltValueField(wireName: r'refresh_expires_at')
  DateTime get refreshExpiresAt;

  @BuiltValueField(wireName: r'user')
  Me get user;

  @BuiltValueField(wireName: r'is_new_user')
  bool? get isNewUser;

  AuthResult._();

  factory AuthResult([void updates(AuthResultBuilder b)]) = _$AuthResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AuthResultBuilder b) => b
      ..tokenType = AuthResultTokenTypeEnum.valueOf('bearer')
      ..isNewUser = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<AuthResult> get serializer => _$AuthResultSerializer();
}

class _$AuthResultSerializer implements PrimitiveSerializer<AuthResult> {
  @override
  final Iterable<Type> types = const [AuthResult, _$AuthResult];

  @override
  final String wireName = r'AuthResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AuthResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.tokenType != null) {
      yield r'token_type';
      yield serializers.serialize(
        object.tokenType,
        specifiedType: const FullType(AuthResultTokenTypeEnum),
      );
    }
    yield r'access_token';
    yield serializers.serialize(
      object.accessToken,
      specifiedType: const FullType(String),
    );
    yield r'expires_in';
    yield serializers.serialize(
      object.expiresIn,
      specifiedType: const FullType(int),
    );
    yield r'refresh_token';
    yield serializers.serialize(
      object.refreshToken,
      specifiedType: const FullType(String),
    );
    yield r'refresh_expires_at';
    yield serializers.serialize(
      object.refreshExpiresAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'user';
    yield serializers.serialize(
      object.user,
      specifiedType: const FullType(Me),
    );
    if (object.isNewUser != null) {
      yield r'is_new_user';
      yield serializers.serialize(
        object.isNewUser,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AuthResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AuthResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'token_type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AuthResultTokenTypeEnum),
          ) as AuthResultTokenTypeEnum;
          result.tokenType = valueDes;
          break;
        case r'access_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accessToken = valueDes;
          break;
        case r'expires_in':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expiresIn = valueDes;
          break;
        case r'refresh_token':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.refreshToken = valueDes;
          break;
        case r'refresh_expires_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.refreshExpiresAt = valueDes;
          break;
        case r'user':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Me),
          ) as Me;
          result.user.replace(valueDes);
          break;
        case r'is_new_user':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isNewUser = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AuthResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AuthResultBuilder();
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

class AuthResultTokenTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'bearer')
  static const AuthResultTokenTypeEnum bearer = _$authResultTokenTypeEnum_bearer;

  static Serializer<AuthResultTokenTypeEnum> get serializer => _$authResultTokenTypeEnumSerializer;

  const AuthResultTokenTypeEnum._(String name): super(name);

  static BuiltSet<AuthResultTokenTypeEnum> get values => _$authResultTokenTypeEnumValues;
  static AuthResultTokenTypeEnum valueOf(String name) => _$authResultTokenTypeEnumValueOf(name);
}

