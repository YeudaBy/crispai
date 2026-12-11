// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_queue.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ReportQueue _$active = const ReportQueue._('active');
const ReportQueue _$open = const ReportQueue._('open');
const ReportQueue _$inReview = const ReportQueue._('inReview');
const ReportQueue _$actioned = const ReportQueue._('actioned');
const ReportQueue _$dismissed = const ReportQueue._('dismissed');

ReportQueue _$valueOf(String name) {
  switch (name) {
    case 'active':
      return _$active;
    case 'open':
      return _$open;
    case 'inReview':
      return _$inReview;
    case 'actioned':
      return _$actioned;
    case 'dismissed':
      return _$dismissed;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ReportQueue> _$values =
    BuiltSet<ReportQueue>(const <ReportQueue>[
  _$active,
  _$open,
  _$inReview,
  _$actioned,
  _$dismissed,
]);

class _$ReportQueueMeta {
  const _$ReportQueueMeta();
  ReportQueue get active => _$active;
  ReportQueue get open => _$open;
  ReportQueue get inReview => _$inReview;
  ReportQueue get actioned => _$actioned;
  ReportQueue get dismissed => _$dismissed;
  ReportQueue valueOf(String name) => _$valueOf(name);
  BuiltSet<ReportQueue> get values => _$values;
}

abstract class _$ReportQueueMixin {
  // ignore: non_constant_identifier_names
  _$ReportQueueMeta get ReportQueue => const _$ReportQueueMeta();
}

Serializer<ReportQueue> _$reportQueueSerializer = _$ReportQueueSerializer();

class _$ReportQueueSerializer implements PrimitiveSerializer<ReportQueue> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'active': 'active',
    'open': 'open',
    'inReview': 'in_review',
    'actioned': 'actioned',
    'dismissed': 'dismissed',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'active': 'active',
    'open': 'open',
    'in_review': 'inReview',
    'actioned': 'actioned',
    'dismissed': 'dismissed',
  };

  @override
  final Iterable<Type> types = const <Type>[ReportQueue];
  @override
  final String wireName = 'ReportQueue';

  @override
  Object serialize(Serializers serializers, ReportQueue object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ReportQueue deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ReportQueue.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
