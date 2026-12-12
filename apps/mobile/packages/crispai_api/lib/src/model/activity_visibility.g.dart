// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_visibility.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ActivityVisibility _$public = const ActivityVisibility._('public');
const ActivityVisibility _$followers = const ActivityVisibility._('followers');
const ActivityVisibility _$anonymous = const ActivityVisibility._('anonymous');

ActivityVisibility _$valueOf(String name) {
  switch (name) {
    case 'public':
      return _$public;
    case 'followers':
      return _$followers;
    case 'anonymous':
      return _$anonymous;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ActivityVisibility> _$values =
    BuiltSet<ActivityVisibility>(const <ActivityVisibility>[
  _$public,
  _$followers,
  _$anonymous,
]);

class _$ActivityVisibilityMeta {
  const _$ActivityVisibilityMeta();
  ActivityVisibility get public => _$public;
  ActivityVisibility get followers => _$followers;
  ActivityVisibility get anonymous => _$anonymous;
  ActivityVisibility valueOf(String name) => _$valueOf(name);
  BuiltSet<ActivityVisibility> get values => _$values;
}

abstract class _$ActivityVisibilityMixin {
  // ignore: non_constant_identifier_names
  _$ActivityVisibilityMeta get ActivityVisibility =>
      const _$ActivityVisibilityMeta();
}

Serializer<ActivityVisibility> _$activityVisibilitySerializer =
    _$ActivityVisibilitySerializer();

class _$ActivityVisibilitySerializer
    implements PrimitiveSerializer<ActivityVisibility> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'public': 'public',
    'followers': 'followers',
    'anonymous': 'anonymous',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'public': 'public',
    'followers': 'followers',
    'anonymous': 'anonymous',
  };

  @override
  final Iterable<Type> types = const <Type>[ActivityVisibility];
  @override
  final String wireName = 'ActivityVisibility';

  @override
  Object serialize(Serializers serializers, ActivityVisibility object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ActivityVisibility deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ActivityVisibility.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
