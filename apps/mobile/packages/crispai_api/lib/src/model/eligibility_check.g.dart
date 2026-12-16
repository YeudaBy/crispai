// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'eligibility_check.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const EligibilityCheck _$emailVerified =
    const EligibilityCheck._('emailVerified');
const EligibilityCheck _$mfaEnabled = const EligibilityCheck._('mfaEnabled');
const EligibilityCheck _$profileComplete =
    const EligibilityCheck._('profileComplete');
const EligibilityCheck _$minRecipes = const EligibilityCheck._('minRecipes');
const EligibilityCheck _$accountAge = const EligibilityCheck._('accountAge');

EligibilityCheck _$valueOf(String name) {
  switch (name) {
    case 'emailVerified':
      return _$emailVerified;
    case 'mfaEnabled':
      return _$mfaEnabled;
    case 'profileComplete':
      return _$profileComplete;
    case 'minRecipes':
      return _$minRecipes;
    case 'accountAge':
      return _$accountAge;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<EligibilityCheck> _$values =
    BuiltSet<EligibilityCheck>(const <EligibilityCheck>[
  _$emailVerified,
  _$mfaEnabled,
  _$profileComplete,
  _$minRecipes,
  _$accountAge,
]);

class _$EligibilityCheckMeta {
  const _$EligibilityCheckMeta();
  EligibilityCheck get emailVerified => _$emailVerified;
  EligibilityCheck get mfaEnabled => _$mfaEnabled;
  EligibilityCheck get profileComplete => _$profileComplete;
  EligibilityCheck get minRecipes => _$minRecipes;
  EligibilityCheck get accountAge => _$accountAge;
  EligibilityCheck valueOf(String name) => _$valueOf(name);
  BuiltSet<EligibilityCheck> get values => _$values;
}

abstract class _$EligibilityCheckMixin {
  // ignore: non_constant_identifier_names
  _$EligibilityCheckMeta get EligibilityCheck => const _$EligibilityCheckMeta();
}

Serializer<EligibilityCheck> _$eligibilityCheckSerializer =
    _$EligibilityCheckSerializer();

class _$EligibilityCheckSerializer
    implements PrimitiveSerializer<EligibilityCheck> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'emailVerified': 'email_verified',
    'mfaEnabled': 'mfa_enabled',
    'profileComplete': 'profile_complete',
    'minRecipes': 'min_recipes',
    'accountAge': 'account_age',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'email_verified': 'emailVerified',
    'mfa_enabled': 'mfaEnabled',
    'profile_complete': 'profileComplete',
    'min_recipes': 'minRecipes',
    'account_age': 'accountAge',
  };

  @override
  final Iterable<Type> types = const <Type>[EligibilityCheck];
  @override
  final String wireName = 'EligibilityCheck';

  @override
  Object serialize(Serializers serializers, EligibilityCheck object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  EligibilityCheck deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      EligibilityCheck.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
