//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'client_kind.g.dart';

class ClientKind extends EnumClass {

  @BuiltValueEnumConst(wireName: r'web')
  static const ClientKind web = _$web;
  @BuiltValueEnumConst(wireName: r'ios')
  static const ClientKind ios = _$ios;
  @BuiltValueEnumConst(wireName: r'android')
  static const ClientKind android = _$android;
  @BuiltValueEnumConst(wireName: r'admin')
  static const ClientKind admin = _$admin;

  static Serializer<ClientKind> get serializer => _$clientKindSerializer;

  const ClientKind._(String name): super(name);

  static BuiltSet<ClientKind> get values => _$values;
  static ClientKind valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ClientKindMixin = Object with _$ClientKindMixin;

