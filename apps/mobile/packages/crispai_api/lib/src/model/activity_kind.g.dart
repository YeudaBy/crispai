// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ActivityKind _$cooked = const ActivityKind._('cooked');
const ActivityKind _$published = const ActivityKind._('published');
const ActivityKind _$commented = const ActivityKind._('commented');

ActivityKind _$valueOf(String name) {
  switch (name) {
    case 'cooked':
      return _$cooked;
    case 'published':
      return _$published;
    case 'commented':
      return _$commented;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ActivityKind> _$values =
    BuiltSet<ActivityKind>(const <ActivityKind>[
  _$cooked,
  _$published,
  _$commented,
]);

class _$ActivityKindMeta {
  const _$ActivityKindMeta();
  ActivityKind get cooked => _$cooked;
  ActivityKind get published => _$published;
  ActivityKind get commented => _$commented;
  ActivityKind valueOf(String name) => _$valueOf(name);
  BuiltSet<ActivityKind> get values => _$values;
}

abstract class _$ActivityKindMixin {
  // ignore: non_constant_identifier_names
  _$ActivityKindMeta get ActivityKind => const _$ActivityKindMeta();
}

Serializer<ActivityKind> _$activityKindSerializer = _$ActivityKindSerializer();

class _$ActivityKindSerializer implements PrimitiveSerializer<ActivityKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'cooked': 'cooked',
    'published': 'published',
    'commented': 'commented',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'cooked': 'cooked',
    'published': 'published',
    'commented': 'commented',
  };

  @override
  final Iterable<Type> types = const <Type>[ActivityKind];
  @override
  final String wireName = 'ActivityKind';

  @override
  Object serialize(Serializers serializers, ActivityKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ActivityKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ActivityKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
