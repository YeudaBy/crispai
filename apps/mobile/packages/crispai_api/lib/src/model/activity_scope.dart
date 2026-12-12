//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'activity_scope.g.dart';

class ActivityScope extends EnumClass {

  @BuiltValueEnumConst(wireName: r'following')
  static const ActivityScope following = _$following;
  @BuiltValueEnumConst(wireName: r'everyone')
  static const ActivityScope everyone = _$everyone;

  static Serializer<ActivityScope> get serializer => _$activityScopeSerializer;

  const ActivityScope._(String name): super(name);

  static BuiltSet<ActivityScope> get values => _$values;
  static ActivityScope valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ActivityScopeMixin = Object with _$ActivityScopeMixin;

