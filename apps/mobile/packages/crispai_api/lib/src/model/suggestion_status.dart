//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'suggestion_status.g.dart';

class SuggestionStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'pending')
  static const SuggestionStatus pending = _$pending;
  @BuiltValueEnumConst(wireName: r'active')
  static const SuggestionStatus active = _$active;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const SuggestionStatus rejected = _$rejected;

  static Serializer<SuggestionStatus> get serializer => _$suggestionStatusSerializer;

  const SuggestionStatus._(String name): super(name);

  static BuiltSet<SuggestionStatus> get values => _$values;
  static SuggestionStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class SuggestionStatusMixin = Object with _$SuggestionStatusMixin;

