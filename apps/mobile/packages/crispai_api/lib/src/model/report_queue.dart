//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_queue.g.dart';

class ReportQueue extends EnumClass {

  /// Which reports to list. `active` is open and in-review reports, urgent ones first, then oldest first.
  @BuiltValueEnumConst(wireName: r'active')
  static const ReportQueue active = _$active;
  /// Which reports to list. `active` is open and in-review reports, urgent ones first, then oldest first.
  @BuiltValueEnumConst(wireName: r'open')
  static const ReportQueue open = _$open;
  /// Which reports to list. `active` is open and in-review reports, urgent ones first, then oldest first.
  @BuiltValueEnumConst(wireName: r'in_review')
  static const ReportQueue inReview = _$inReview;
  /// Which reports to list. `active` is open and in-review reports, urgent ones first, then oldest first.
  @BuiltValueEnumConst(wireName: r'actioned')
  static const ReportQueue actioned = _$actioned;
  /// Which reports to list. `active` is open and in-review reports, urgent ones first, then oldest first.
  @BuiltValueEnumConst(wireName: r'dismissed')
  static const ReportQueue dismissed = _$dismissed;

  static Serializer<ReportQueue> get serializer => _$reportQueueSerializer;

  const ReportQueue._(String name): super(name);

  static BuiltSet<ReportQueue> get values => _$values;
  static ReportQueue valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ReportQueueMixin = Object with _$ReportQueueMixin;

