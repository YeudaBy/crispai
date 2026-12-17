//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'verification_kind.g.dart';

class VerificationKind extends EnumClass {

  /// The badge a verified account carries (docs/product-spec.md § Creator verification).
  @BuiltValueEnumConst(wireName: r'chef')
  static const VerificationKind chef = _$chef;
  /// The badge a verified account carries (docs/product-spec.md § Creator verification).
  @BuiltValueEnumConst(wireName: r'creator')
  static const VerificationKind creator = _$creator;

  static Serializer<VerificationKind> get serializer => _$verificationKindSerializer;

  const VerificationKind._(String name): super(name);

  static BuiltSet<VerificationKind> get values => _$values;
  static VerificationKind valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class VerificationKindMixin = Object with _$VerificationKindMixin;

