//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_target.g.dart';

class ReportTarget extends EnumClass {

  @BuiltValueEnumConst(wireName: r'recipe')
  static const ReportTarget recipe = _$recipe;
  @BuiltValueEnumConst(wireName: r'comment')
  static const ReportTarget comment = _$comment;
  @BuiltValueEnumConst(wireName: r'user')
  static const ReportTarget user = _$user;
  @BuiltValueEnumConst(wireName: r'cooked_post')
  static const ReportTarget cookedPost = _$cookedPost;

  static Serializer<ReportTarget> get serializer => _$reportTargetSerializer;

  const ReportTarget._(String name): super(name);

  static BuiltSet<ReportTarget> get values => _$values;
  static ReportTarget valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ReportTargetMixin = Object with _$ReportTargetMixin;

