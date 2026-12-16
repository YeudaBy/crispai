//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'eligibility_check.g.dart';

class EligibilityCheck extends EnumClass {

  @BuiltValueEnumConst(wireName: r'email_verified')
  static const EligibilityCheck emailVerified = _$emailVerified;
  @BuiltValueEnumConst(wireName: r'mfa_enabled')
  static const EligibilityCheck mfaEnabled = _$mfaEnabled;
  @BuiltValueEnumConst(wireName: r'profile_complete')
  static const EligibilityCheck profileComplete = _$profileComplete;
  @BuiltValueEnumConst(wireName: r'min_recipes')
  static const EligibilityCheck minRecipes = _$minRecipes;
  @BuiltValueEnumConst(wireName: r'account_age')
  static const EligibilityCheck accountAge = _$accountAge;

  static Serializer<EligibilityCheck> get serializer => _$eligibilityCheckSerializer;

  const EligibilityCheck._(String name): super(name);

  static BuiltSet<EligibilityCheck> get values => _$values;
  static EligibilityCheck valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class EligibilityCheckMixin = Object with _$EligibilityCheckMixin;

