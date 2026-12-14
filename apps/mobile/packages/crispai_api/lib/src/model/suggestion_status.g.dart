// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'suggestion_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SuggestionStatus _$pending = const SuggestionStatus._('pending');
const SuggestionStatus _$active = const SuggestionStatus._('active');
const SuggestionStatus _$rejected = const SuggestionStatus._('rejected');

SuggestionStatus _$valueOf(String name) {
  switch (name) {
    case 'pending':
      return _$pending;
    case 'active':
      return _$active;
    case 'rejected':
      return _$rejected;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SuggestionStatus> _$values =
    BuiltSet<SuggestionStatus>(const <SuggestionStatus>[
  _$pending,
  _$active,
  _$rejected,
]);

class _$SuggestionStatusMeta {
  const _$SuggestionStatusMeta();
  SuggestionStatus get pending => _$pending;
  SuggestionStatus get active => _$active;
  SuggestionStatus get rejected => _$rejected;
  SuggestionStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<SuggestionStatus> get values => _$values;
}

abstract class _$SuggestionStatusMixin {
  // ignore: non_constant_identifier_names
  _$SuggestionStatusMeta get SuggestionStatus => const _$SuggestionStatusMeta();
}

Serializer<SuggestionStatus> _$suggestionStatusSerializer =
    _$SuggestionStatusSerializer();

class _$SuggestionStatusSerializer
    implements PrimitiveSerializer<SuggestionStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'pending': 'pending',
    'active': 'active',
    'rejected': 'rejected',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'pending': 'pending',
    'active': 'active',
    'rejected': 'rejected',
  };

  @override
  final Iterable<Type> types = const <Type>[SuggestionStatus];
  @override
  final String wireName = 'SuggestionStatus';

  @override
  Object serialize(Serializers serializers, SuggestionStatus object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SuggestionStatus deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SuggestionStatus.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
