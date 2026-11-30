// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_type.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const NotificationType _$follow = const NotificationType._('follow');
const NotificationType _$like = const NotificationType._('like');
const NotificationType _$comment = const NotificationType._('comment');
const NotificationType _$reply = const NotificationType._('reply');
const NotificationType _$fork = const NotificationType._('fork');
const NotificationType _$cooked = const NotificationType._('cooked');
const NotificationType _$mention = const NotificationType._('mention');
const NotificationType _$system = const NotificationType._('system');

NotificationType _$valueOf(String name) {
  switch (name) {
    case 'follow':
      return _$follow;
    case 'like':
      return _$like;
    case 'comment':
      return _$comment;
    case 'reply':
      return _$reply;
    case 'fork':
      return _$fork;
    case 'cooked':
      return _$cooked;
    case 'mention':
      return _$mention;
    case 'system':
      return _$system;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<NotificationType> _$values =
    BuiltSet<NotificationType>(const <NotificationType>[
  _$follow,
  _$like,
  _$comment,
  _$reply,
  _$fork,
  _$cooked,
  _$mention,
  _$system,
]);

class _$NotificationTypeMeta {
  const _$NotificationTypeMeta();
  NotificationType get follow => _$follow;
  NotificationType get like => _$like;
  NotificationType get comment => _$comment;
  NotificationType get reply => _$reply;
  NotificationType get fork => _$fork;
  NotificationType get cooked => _$cooked;
  NotificationType get mention => _$mention;
  NotificationType get system => _$system;
  NotificationType valueOf(String name) => _$valueOf(name);
  BuiltSet<NotificationType> get values => _$values;
}

abstract class _$NotificationTypeMixin {
  // ignore: non_constant_identifier_names
  _$NotificationTypeMeta get NotificationType => const _$NotificationTypeMeta();
}

Serializer<NotificationType> _$notificationTypeSerializer =
    _$NotificationTypeSerializer();

class _$NotificationTypeSerializer
    implements PrimitiveSerializer<NotificationType> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'follow': 'follow',
    'like': 'like',
    'comment': 'comment',
    'reply': 'reply',
    'fork': 'fork',
    'cooked': 'cooked',
    'mention': 'mention',
    'system': 'system',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'follow': 'follow',
    'like': 'like',
    'comment': 'comment',
    'reply': 'reply',
    'fork': 'fork',
    'cooked': 'cooked',
    'mention': 'mention',
    'system': 'system',
  };

  @override
  final Iterable<Type> types = const <Type>[NotificationType];
  @override
  final String wireName = 'NotificationType';

  @override
  Object serialize(Serializers serializers, NotificationType object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  NotificationType deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      NotificationType.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
