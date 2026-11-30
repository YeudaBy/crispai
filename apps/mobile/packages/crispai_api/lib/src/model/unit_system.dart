//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'unit_system.g.dart';

class UnitSystem extends EnumClass {

  @BuiltValueEnumConst(wireName: r'metric')
  static const UnitSystem metric = _$metric;
  @BuiltValueEnumConst(wireName: r'imperial')
  static const UnitSystem imperial = _$imperial;
  @BuiltValueEnumConst(wireName: r'both')
  static const UnitSystem both = _$both;

  static Serializer<UnitSystem> get serializer => _$unitSystemSerializer;

  const UnitSystem._(String name): super(name);

  static BuiltSet<UnitSystem> get values => _$values;
  static UnitSystem valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class UnitSystemMixin = Object with _$UnitSystemMixin;

