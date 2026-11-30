//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'measurement_system.g.dart';

class MeasurementSystem extends EnumClass {

  /// A user's preferred system for display (no `both`).
  @BuiltValueEnumConst(wireName: r'metric')
  static const MeasurementSystem metric = _$metric;
  /// A user's preferred system for display (no `both`).
  @BuiltValueEnumConst(wireName: r'imperial')
  static const MeasurementSystem imperial = _$imperial;

  static Serializer<MeasurementSystem> get serializer => _$measurementSystemSerializer;

  const MeasurementSystem._(String name): super(name);

  static BuiltSet<MeasurementSystem> get values => _$values;
  static MeasurementSystem valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class MeasurementSystemMixin = Object with _$MeasurementSystemMixin;

