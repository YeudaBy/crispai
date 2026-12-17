// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verification_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const VerificationKind _$chef = const VerificationKind._('chef');
const VerificationKind _$creator = const VerificationKind._('creator');

VerificationKind _$valueOf(String name) {
  switch (name) {
    case 'chef':
      return _$chef;
    case 'creator':
      return _$creator;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<VerificationKind> _$values =
    BuiltSet<VerificationKind>(const <VerificationKind>[
  _$chef,
  _$creator,
]);

class _$VerificationKindMeta {
  const _$VerificationKindMeta();
  VerificationKind get chef => _$chef;
  VerificationKind get creator => _$creator;
  VerificationKind valueOf(String name) => _$valueOf(name);
  BuiltSet<VerificationKind> get values => _$values;
}

abstract class _$VerificationKindMixin {
  // ignore: non_constant_identifier_names
  _$VerificationKindMeta get VerificationKind => const _$VerificationKindMeta();
}

Serializer<VerificationKind> _$verificationKindSerializer =
    _$VerificationKindSerializer();

class _$VerificationKindSerializer
    implements PrimitiveSerializer<VerificationKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'chef': 'chef',
    'creator': 'creator',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'chef': 'chef',
    'creator': 'creator',
  };

  @override
  final Iterable<Type> types = const <Type>[VerificationKind];
  @override
  final String wireName = 'VerificationKind';

  @override
  Object serialize(Serializers serializers, VerificationKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  VerificationKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      VerificationKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
