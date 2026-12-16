//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'admin_verification_queue.g.dart';

class AdminVerificationQueue extends EnumClass {

  @BuiltValueEnumConst(wireName: r'pending')
  static const AdminVerificationQueue pending = _$pending;
  @BuiltValueEnumConst(wireName: r'approved')
  static const AdminVerificationQueue approved = _$approved;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const AdminVerificationQueue rejected = _$rejected;
  @BuiltValueEnumConst(wireName: r'withdrawn')
  static const AdminVerificationQueue withdrawn = _$withdrawn;
  @BuiltValueEnumConst(wireName: r'revoked')
  static const AdminVerificationQueue revoked = _$revoked;

  static Serializer<AdminVerificationQueue> get serializer => _$adminVerificationQueueSerializer;

  const AdminVerificationQueue._(String name): super(name);

  static BuiltSet<AdminVerificationQueue> get values => _$values;
  static AdminVerificationQueue valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class AdminVerificationQueueMixin = Object with _$AdminVerificationQueueMixin;

