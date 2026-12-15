// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reaction_target.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ReactionTarget _$recipe = const ReactionTarget._('recipe');
const ReactionTarget _$comment = const ReactionTarget._('comment');
const ReactionTarget _$cookedPost = const ReactionTarget._('cookedPost');

ReactionTarget _$valueOf(String name) {
  switch (name) {
    case 'recipe':
      return _$recipe;
    case 'comment':
      return _$comment;
    case 'cookedPost':
      return _$cookedPost;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ReactionTarget> _$values =
    BuiltSet<ReactionTarget>(const <ReactionTarget>[
  _$recipe,
  _$comment,
  _$cookedPost,
]);

class _$ReactionTargetMeta {
  const _$ReactionTargetMeta();
  ReactionTarget get recipe => _$recipe;
  ReactionTarget get comment => _$comment;
  ReactionTarget get cookedPost => _$cookedPost;
  ReactionTarget valueOf(String name) => _$valueOf(name);
  BuiltSet<ReactionTarget> get values => _$values;
}

abstract class _$ReactionTargetMixin {
  // ignore: non_constant_identifier_names
  _$ReactionTargetMeta get ReactionTarget => const _$ReactionTargetMeta();
}

Serializer<ReactionTarget> _$reactionTargetSerializer =
    _$ReactionTargetSerializer();

class _$ReactionTargetSerializer
    implements PrimitiveSerializer<ReactionTarget> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'recipe': 'recipe',
    'comment': 'comment',
    'cookedPost': 'cooked_post',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'recipe': 'recipe',
    'comment': 'comment',
    'cooked_post': 'cookedPost',
  };

  @override
  final Iterable<Type> types = const <Type>[ReactionTarget];
  @override
  final String wireName = 'ReactionTarget';

  @override
  Object serialize(Serializers serializers, ReactionTarget object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ReactionTarget deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ReactionTarget.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
