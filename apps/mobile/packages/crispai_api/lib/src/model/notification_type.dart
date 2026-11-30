//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'notification_type.g.dart';

class NotificationType extends EnumClass {

  @BuiltValueEnumConst(wireName: r'follow')
  static const NotificationType follow = _$follow;
  @BuiltValueEnumConst(wireName: r'like')
  static const NotificationType like = _$like;
  @BuiltValueEnumConst(wireName: r'comment')
  static const NotificationType comment = _$comment;
  @BuiltValueEnumConst(wireName: r'reply')
  static const NotificationType reply = _$reply;
  @BuiltValueEnumConst(wireName: r'fork')
  static const NotificationType fork = _$fork;
  @BuiltValueEnumConst(wireName: r'cooked')
  static const NotificationType cooked = _$cooked;
  @BuiltValueEnumConst(wireName: r'mention')
  static const NotificationType mention = _$mention;
  @BuiltValueEnumConst(wireName: r'system')
  static const NotificationType system = _$system;

  static Serializer<NotificationType> get serializer => _$notificationTypeSerializer;

  const NotificationType._(String name): super(name);

  static BuiltSet<NotificationType> get values => _$values;
  static NotificationType valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class NotificationTypeMixin = Object with _$NotificationTypeMixin;

