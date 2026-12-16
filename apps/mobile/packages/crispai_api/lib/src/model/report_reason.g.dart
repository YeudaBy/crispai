// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_reason.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ReportReason _$spam = const ReportReason._('spam');
const ReportReason _$abuse = const ReportReason._('abuse');
const ReportReason _$copyright = const ReportReason._('copyright');
const ReportReason _$dangerous = const ReportReason._('dangerous');
const ReportReason _$nsfw = const ReportReason._('nsfw');
const ReportReason _$impersonation = const ReportReason._('impersonation');
const ReportReason _$other = const ReportReason._('other');

ReportReason _$valueOf(String name) {
  switch (name) {
    case 'spam':
      return _$spam;
    case 'abuse':
      return _$abuse;
    case 'copyright':
      return _$copyright;
    case 'dangerous':
      return _$dangerous;
    case 'nsfw':
      return _$nsfw;
    case 'impersonation':
      return _$impersonation;
    case 'other':
      return _$other;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ReportReason> _$values =
    BuiltSet<ReportReason>(const <ReportReason>[
  _$spam,
  _$abuse,
  _$copyright,
  _$dangerous,
  _$nsfw,
  _$impersonation,
  _$other,
]);

class _$ReportReasonMeta {
  const _$ReportReasonMeta();
  ReportReason get spam => _$spam;
  ReportReason get abuse => _$abuse;
  ReportReason get copyright => _$copyright;
  ReportReason get dangerous => _$dangerous;
  ReportReason get nsfw => _$nsfw;
  ReportReason get impersonation => _$impersonation;
  ReportReason get other => _$other;
  ReportReason valueOf(String name) => _$valueOf(name);
  BuiltSet<ReportReason> get values => _$values;
}

abstract class _$ReportReasonMixin {
  // ignore: non_constant_identifier_names
  _$ReportReasonMeta get ReportReason => const _$ReportReasonMeta();
}

Serializer<ReportReason> _$reportReasonSerializer = _$ReportReasonSerializer();

class _$ReportReasonSerializer implements PrimitiveSerializer<ReportReason> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'spam': 'spam',
    'abuse': 'abuse',
    'copyright': 'copyright',
    'dangerous': 'dangerous',
    'nsfw': 'nsfw',
    'impersonation': 'impersonation',
    'other': 'other',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'spam': 'spam',
    'abuse': 'abuse',
    'copyright': 'copyright',
    'dangerous': 'dangerous',
    'nsfw': 'nsfw',
    'impersonation': 'impersonation',
    'other': 'other',
  };

  @override
  final Iterable<Type> types = const <Type>[ReportReason];
  @override
  final String wireName = 'ReportReason';

  @override
  Object serialize(Serializers serializers, ReportReason object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ReportReason deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ReportReason.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
