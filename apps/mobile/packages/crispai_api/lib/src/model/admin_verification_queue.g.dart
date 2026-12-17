// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_verification_queue.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AdminVerificationQueue _$pending =
    const AdminVerificationQueue._('pending');
const AdminVerificationQueue _$approved =
    const AdminVerificationQueue._('approved');
const AdminVerificationQueue _$rejected =
    const AdminVerificationQueue._('rejected');
const AdminVerificationQueue _$withdrawn =
    const AdminVerificationQueue._('withdrawn');
const AdminVerificationQueue _$revoked =
    const AdminVerificationQueue._('revoked');

AdminVerificationQueue _$valueOf(String name) {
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

final BuiltSet<AdminVerificationQueue> _$values =
    BuiltSet<AdminVerificationQueue>(const <AdminVerificationQueue>[
  _$pending,
  _$approved,
  _$rejected,
  _$withdrawn,
  _$revoked,
]);

class _$AdminVerificationQueueMeta {
  const _$AdminVerificationQueueMeta();
  AdminVerificationQueue get pending => _$pending;
  AdminVerificationQueue get approved => _$approved;
  AdminVerificationQueue get rejected => _$rejected;
  AdminVerificationQueue get withdrawn => _$withdrawn;
  AdminVerificationQueue get revoked => _$revoked;
  AdminVerificationQueue valueOf(String name) => _$valueOf(name);
  BuiltSet<AdminVerificationQueue> get values => _$values;
}

abstract class _$AdminVerificationQueueMixin {
  // ignore: non_constant_identifier_names
  _$AdminVerificationQueueMeta get AdminVerificationQueue =>
      const _$AdminVerificationQueueMeta();
}

Serializer<AdminVerificationQueue> _$adminVerificationQueueSerializer =
    _$AdminVerificationQueueSerializer();

class _$AdminVerificationQueueSerializer
    implements PrimitiveSerializer<AdminVerificationQueue> {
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
  final Iterable<Type> types = const <Type>[AdminVerificationQueue];
  @override
  final String wireName = 'AdminVerificationQueue';

  @override
  Object serialize(Serializers serializers, AdminVerificationQueue object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AdminVerificationQueue deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AdminVerificationQueue.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
