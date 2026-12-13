//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'activity_visibility.g.dart';

class ActivityVisibility extends EnumClass {

  /// Who sees your activity (cooked, published, commented) in the activity feed.
  @BuiltValueEnumConst(wireName: r'public')
  static const ActivityVisibility public = _$public;
  /// Who sees your activity (cooked, published, commented) in the activity feed.
  @BuiltValueEnumConst(wireName: r'followers')
  static const ActivityVisibility followers = _$followers;
  /// Who sees your activity (cooked, published, commented) in the activity feed.
  @BuiltValueEnumConst(wireName: r'anonymous')
  static const ActivityVisibility anonymous = _$anonymous;

  static Serializer<ActivityVisibility> get serializer => _$activityVisibilitySerializer;

  const ActivityVisibility._(String name): super(name);

  static BuiltSet<ActivityVisibility> get values => _$values;
  static ActivityVisibility valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ActivityVisibilityMixin = Object with _$ActivityVisibilityMixin;

