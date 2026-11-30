//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'auth_provider.g.dart';

class AuthProvider extends EnumClass {

  @BuiltValueEnumConst(wireName: r'password')
  static const AuthProvider password = _$password;
  @BuiltValueEnumConst(wireName: r'google')
  static const AuthProvider google = _$google;
  @BuiltValueEnumConst(wireName: r'apple')
  static const AuthProvider apple = _$apple;

  static Serializer<AuthProvider> get serializer => _$authProviderSerializer;

  const AuthProvider._(String name): super(name);

  static BuiltSet<AuthProvider> get values => _$values;
  static AuthProvider valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class AuthProviderMixin = Object with _$AuthProviderMixin;

