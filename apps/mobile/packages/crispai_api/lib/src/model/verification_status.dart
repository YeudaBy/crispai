//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'verification_status.g.dart';

class VerificationStatus extends EnumClass {

  @BuiltValueEnumConst(wireName: r'pending')
  static const VerificationStatus pending = _$pending;
  @BuiltValueEnumConst(wireName: r'approved')
  static const VerificationStatus approved = _$approved;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const VerificationStatus rejected = _$rejected;
  @BuiltValueEnumConst(wireName: r'withdrawn')
  static const VerificationStatus withdrawn = _$withdrawn;
  @BuiltValueEnumConst(wireName: r'revoked')
  static const VerificationStatus revoked = _$revoked;

  static Serializer<VerificationStatus> get serializer => _$verificationStatusSerializer;

  const VerificationStatus._(String name): super(name);

  static BuiltSet<VerificationStatus> get values => _$values;
  static VerificationStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class VerificationStatusMixin = Object with _$VerificationStatusMixin;

