//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reaction_emoji.g.dart';

class ReactionEmoji extends EnumClass {

  /// A fixed set, stored by name; clients draw the emoji.
  @BuiltValueEnumConst(wireName: r'heart')
  static const ReactionEmoji heart = _$heart;
  /// A fixed set, stored by name; clients draw the emoji.
  @BuiltValueEnumConst(wireName: r'yum')
  static const ReactionEmoji yum = _$yum;
  /// A fixed set, stored by name; clients draw the emoji.
  @BuiltValueEnumConst(wireName: r'fire')
  static const ReactionEmoji fire = _$fire;
  /// A fixed set, stored by name; clients draw the emoji.
  @BuiltValueEnumConst(wireName: r'clap')
  static const ReactionEmoji clap = _$clap;
  /// A fixed set, stored by name; clients draw the emoji.
  @BuiltValueEnumConst(wireName: r'laugh')
  static const ReactionEmoji laugh = _$laugh;
  /// A fixed set, stored by name; clients draw the emoji.
  @BuiltValueEnumConst(wireName: r'wow')
  static const ReactionEmoji wow = _$wow;

  static Serializer<ReactionEmoji> get serializer => _$reactionEmojiSerializer;

  const ReactionEmoji._(String name): super(name);

  static BuiltSet<ReactionEmoji> get values => _$values;
  static ReactionEmoji valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class ReactionEmojiMixin = Object with _$ReactionEmojiMixin;

