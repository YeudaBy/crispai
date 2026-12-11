//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'default_avatar.g.dart';

class DefaultAvatar extends EnumClass {

  @BuiltValueEnumConst(wireName: r'pot')
  static const DefaultAvatar pot = _$pot;
  @BuiltValueEnumConst(wireName: r'whisk')
  static const DefaultAvatar whisk = _$whisk;
  @BuiltValueEnumConst(wireName: r'rolling_pin')
  static const DefaultAvatar rollingPin = _$rollingPin;
  @BuiltValueEnumConst(wireName: r'bread')
  static const DefaultAvatar bread = _$bread;
  @BuiltValueEnumConst(wireName: r'cookie')
  static const DefaultAvatar cookie = _$cookie;
  @BuiltValueEnumConst(wireName: r'egg')
  static const DefaultAvatar egg = _$egg;
  @BuiltValueEnumConst(wireName: r'mug')
  static const DefaultAvatar mug = _$mug;
  @BuiltValueEnumConst(wireName: r'spoon')
  static const DefaultAvatar spoon = _$spoon;
  @BuiltValueEnumConst(wireName: r'cupcake')
  static const DefaultAvatar cupcake = _$cupcake;
  @BuiltValueEnumConst(wireName: r'pan')
  static const DefaultAvatar pan = _$pan;

  static Serializer<DefaultAvatar> get serializer => _$defaultAvatarSerializer;

  const DefaultAvatar._(String name): super(name);

  static BuiltSet<DefaultAvatar> get values => _$values;
  static DefaultAvatar valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class DefaultAvatarMixin = Object with _$DefaultAvatarMixin;

