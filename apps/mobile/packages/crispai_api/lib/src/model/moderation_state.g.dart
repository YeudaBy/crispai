// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moderation_state.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ModerationState _$ok = const ModerationState._('ok');
const ModerationState _$hidden = const ModerationState._('hidden');
const ModerationState _$underReview = const ModerationState._('underReview');

ModerationState _$valueOf(String name) {
  switch (name) {
    case 'ok':
      return _$ok;
    case 'hidden':
      return _$hidden;
    case 'underReview':
      return _$underReview;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ModerationState> _$values =
    BuiltSet<ModerationState>(const <ModerationState>[
  _$ok,
  _$hidden,
  _$underReview,
]);

class _$ModerationStateMeta {
  const _$ModerationStateMeta();
  ModerationState get ok => _$ok;
  ModerationState get hidden => _$hidden;
  ModerationState get underReview => _$underReview;
  ModerationState valueOf(String name) => _$valueOf(name);
  BuiltSet<ModerationState> get values => _$values;
}

abstract class _$ModerationStateMixin {
  // ignore: non_constant_identifier_names
  _$ModerationStateMeta get ModerationState => const _$ModerationStateMeta();
}

Serializer<ModerationState> _$moderationStateSerializer =
    _$ModerationStateSerializer();

class _$ModerationStateSerializer
    implements PrimitiveSerializer<ModerationState> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'ok': 'ok',
    'hidden': 'hidden',
    'underReview': 'under_review',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'ok': 'ok',
    'hidden': 'hidden',
    'under_review': 'underReview',
  };

  @override
  final Iterable<Type> types = const <Type>[ModerationState];
  @override
  final String wireName = 'ModerationState';

  @override
  Object serialize(Serializers serializers, ModerationState object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ModerationState deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ModerationState.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
