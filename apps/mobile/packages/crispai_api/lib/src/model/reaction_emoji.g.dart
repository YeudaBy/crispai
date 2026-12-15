// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reaction_emoji.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ReactionEmoji _$heart = const ReactionEmoji._('heart');
const ReactionEmoji _$yum = const ReactionEmoji._('yum');
const ReactionEmoji _$fire = const ReactionEmoji._('fire');
const ReactionEmoji _$clap = const ReactionEmoji._('clap');
const ReactionEmoji _$laugh = const ReactionEmoji._('laugh');
const ReactionEmoji _$wow = const ReactionEmoji._('wow');

ReactionEmoji _$valueOf(String name) {
  switch (name) {
    case 'heart':
      return _$heart;
    case 'yum':
      return _$yum;
    case 'fire':
      return _$fire;
    case 'clap':
      return _$clap;
    case 'laugh':
      return _$laugh;
    case 'wow':
      return _$wow;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ReactionEmoji> _$values =
    BuiltSet<ReactionEmoji>(const <ReactionEmoji>[
  _$heart,
  _$yum,
  _$fire,
  _$clap,
  _$laugh,
  _$wow,
]);

class _$ReactionEmojiMeta {
  const _$ReactionEmojiMeta();
  ReactionEmoji get heart => _$heart;
  ReactionEmoji get yum => _$yum;
  ReactionEmoji get fire => _$fire;
  ReactionEmoji get clap => _$clap;
  ReactionEmoji get laugh => _$laugh;
  ReactionEmoji get wow => _$wow;
  ReactionEmoji valueOf(String name) => _$valueOf(name);
  BuiltSet<ReactionEmoji> get values => _$values;
}

abstract class _$ReactionEmojiMixin {
  // ignore: non_constant_identifier_names
  _$ReactionEmojiMeta get ReactionEmoji => const _$ReactionEmojiMeta();
}

Serializer<ReactionEmoji> _$reactionEmojiSerializer =
    _$ReactionEmojiSerializer();

class _$ReactionEmojiSerializer implements PrimitiveSerializer<ReactionEmoji> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'heart': 'heart',
    'yum': 'yum',
    'fire': 'fire',
    'clap': 'clap',
    'laugh': 'laugh',
    'wow': 'wow',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'heart': 'heart',
    'yum': 'yum',
    'fire': 'fire',
    'clap': 'clap',
    'laugh': 'laugh',
    'wow': 'wow',
  };

  @override
  final Iterable<Type> types = const <Type>[ReactionEmoji];
  @override
  final String wireName = 'ReactionEmoji';

  @override
  Object serialize(Serializers serializers, ReactionEmoji object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ReactionEmoji deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ReactionEmoji.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
