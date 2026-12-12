// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_scope.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ActivityScope _$following = const ActivityScope._('following');
const ActivityScope _$everyone = const ActivityScope._('everyone');

ActivityScope _$valueOf(String name) {
  switch (name) {
    case 'following':
      return _$following;
    case 'everyone':
      return _$everyone;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ActivityScope> _$values =
    BuiltSet<ActivityScope>(const <ActivityScope>[
  _$following,
  _$everyone,
]);

class _$ActivityScopeMeta {
  const _$ActivityScopeMeta();
  ActivityScope get following => _$following;
  ActivityScope get everyone => _$everyone;
  ActivityScope valueOf(String name) => _$valueOf(name);
  BuiltSet<ActivityScope> get values => _$values;
}

abstract class _$ActivityScopeMixin {
  // ignore: non_constant_identifier_names
  _$ActivityScopeMeta get ActivityScope => const _$ActivityScopeMeta();
}

Serializer<ActivityScope> _$activityScopeSerializer =
    _$ActivityScopeSerializer();

class _$ActivityScopeSerializer implements PrimitiveSerializer<ActivityScope> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'following': 'following',
    'everyone': 'everyone',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'following': 'following',
    'everyone': 'everyone',
  };

  @override
  final Iterable<Type> types = const <Type>[ActivityScope];
  @override
  final String wireName = 'ActivityScope';

  @override
  Object serialize(Serializers serializers, ActivityScope object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ActivityScope deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ActivityScope.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
