//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'dimension.g.dart';

class Dimension extends EnumClass {

  @BuiltValueEnumConst(wireName: r'mass')
  static const Dimension mass = _$mass;
  @BuiltValueEnumConst(wireName: r'volume')
  static const Dimension volume = _$volume;
  @BuiltValueEnumConst(wireName: r'count')
  static const Dimension count = _$count;
  @BuiltValueEnumConst(wireName: r'other')
  static const Dimension other = _$other;

  static Serializer<Dimension> get serializer => _$dimensionSerializer;

  const Dimension._(String name): super(name);

  static BuiltSet<Dimension> get values => _$values;
  static Dimension valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class DimensionMixin = Object with _$DimensionMixin;

