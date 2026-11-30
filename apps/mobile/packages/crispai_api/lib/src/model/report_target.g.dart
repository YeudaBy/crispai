// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_target.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ReportTarget _$recipe = const ReportTarget._('recipe');
const ReportTarget _$comment = const ReportTarget._('comment');
const ReportTarget _$user = const ReportTarget._('user');
const ReportTarget _$cookedPost = const ReportTarget._('cookedPost');

ReportTarget _$valueOf(String name) {
  switch (name) {
    case 'recipe':
      return _$recipe;
    case 'comment':
      return _$comment;
    case 'user':
      return _$user;
    case 'cookedPost':
      return _$cookedPost;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ReportTarget> _$values =
    BuiltSet<ReportTarget>(const <ReportTarget>[
  _$recipe,
  _$comment,
  _$user,
  _$cookedPost,
]);

class _$ReportTargetMeta {
  const _$ReportTargetMeta();
  ReportTarget get recipe => _$recipe;
  ReportTarget get comment => _$comment;
  ReportTarget get user => _$user;
  ReportTarget get cookedPost => _$cookedPost;
  ReportTarget valueOf(String name) => _$valueOf(name);
  BuiltSet<ReportTarget> get values => _$values;
}

abstract class _$ReportTargetMixin {
  // ignore: non_constant_identifier_names
  _$ReportTargetMeta get ReportTarget => const _$ReportTargetMeta();
}

Serializer<ReportTarget> _$reportTargetSerializer = _$ReportTargetSerializer();

class _$ReportTargetSerializer implements PrimitiveSerializer<ReportTarget> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'recipe': 'recipe',
    'comment': 'comment',
    'user': 'user',
    'cookedPost': 'cooked_post',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'recipe': 'recipe',
    'comment': 'comment',
    'user': 'user',
    'cooked_post': 'cookedPost',
  };

  @override
  final Iterable<Type> types = const <Type>[ReportTarget];
  @override
  final String wireName = 'ReportTarget';

  @override
  Object serialize(Serializers serializers, ReportTarget object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ReportTarget deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ReportTarget.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
