//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'activity_kind.g.dart';

class ActivityKind extends EnumClass {

  @BuiltValueEnumConst(wireName: r'cooked')
  static const ActivityKind cooked = _$cooked;
  @BuiltValueEnumConst(wireName: r'published')
  static const ActivityKind published = _$published;
  @BuiltValueEnumConst(wireName: r'commented')
  static const ActivityKind commented = _$commented;

  static Serializer<ActivityKind> get serializer => _$activityKindSerializer;

  const ActivityKind._(String name): super(name);

  static BuiltSet<ActivityKind> get values => _$values;
  static ActivityKind valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ActivityKindMixin = Object with _$ActivityKindMixin;

