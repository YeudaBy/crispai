// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verification_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const VerificationStatus _$pending = const VerificationStatus._('pending');
const VerificationStatus _$approved = const VerificationStatus._('approved');
const VerificationStatus _$rejected = const VerificationStatus._('rejected');
const VerificationStatus _$withdrawn = const VerificationStatus._('withdrawn');
const VerificationStatus _$revoked = const VerificationStatus._('revoked');

VerificationStatus _$valueOf(String name) {
  switch (name) {
    case 'pending':
      return _$pending;
    case 'approved':
      return _$approved;
    case 'rejected':
      return _$rejected;
    case 'withdrawn':
      return _$withdrawn;
    case 'revoked':
      return _$revoked;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<VerificationStatus> _$values =
    BuiltSet<VerificationStatus>(const <VerificationStatus>[
  _$pending,
  _$approved,
  _$rejected,
  _$withdrawn,
  _$revoked,
]);

class _$VerificationStatusMeta {
  const _$VerificationStatusMeta();
  VerificationStatus get pending => _$pending;
  VerificationStatus get approved => _$approved;
  VerificationStatus get rejected => _$rejected;
  VerificationStatus get withdrawn => _$withdrawn;
  VerificationStatus get revoked => _$revoked;
  VerificationStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<VerificationStatus> get values => _$values;
}

abstract class _$VerificationStatusMixin {
  // ignore: non_constant_identifier_names
  _$VerificationStatusMeta get VerificationStatus =>
      const _$VerificationStatusMeta();
}

Serializer<VerificationStatus> _$verificationStatusSerializer =
    _$VerificationStatusSerializer();

class _$VerificationStatusSerializer
    implements PrimitiveSerializer<VerificationStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'pending': 'pending',
    'approved': 'approved',
    'rejected': 'rejected',
    'withdrawn': 'withdrawn',
    'revoked': 'revoked',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'pending': 'pending',
    'approved': 'approved',
    'rejected': 'rejected',
    'withdrawn': 'withdrawn',
    'revoked': 'revoked',
  };

  @override
  final Iterable<Type> types = const <Type>[VerificationStatus];
  @override
  final String wireName = 'VerificationStatus';

  @override
  Object serialize(Serializers serializers, VerificationStatus object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  VerificationStatus deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      VerificationStatus.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
