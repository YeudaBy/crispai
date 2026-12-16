//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'swipe_action.g.dart';

class SwipeAction extends EnumClass {

  @BuiltValueEnumConst(wireName: r'save')
  static const SwipeAction save = _$save;
  @BuiltValueEnumConst(wireName: r'skip')
  static const SwipeAction skip = _$skip;

  static Serializer<SwipeAction> get serializer => _$swipeActionSerializer;

  const SwipeAction._(String name): super(name);

  static BuiltSet<SwipeAction> get values => _$values;
  static SwipeAction valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class SwipeActionMixin = Object with _$SwipeActionMixin;

