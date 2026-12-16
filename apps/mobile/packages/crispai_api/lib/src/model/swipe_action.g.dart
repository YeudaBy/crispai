// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swipe_action.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SwipeAction _$save = const SwipeAction._('save');
const SwipeAction _$skip = const SwipeAction._('skip');

SwipeAction _$valueOf(String name) {
  switch (name) {
    case 'save':
      return _$save;
    case 'skip':
      return _$skip;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SwipeAction> _$values =
    BuiltSet<SwipeAction>(const <SwipeAction>[
  _$save,
  _$skip,
]);

class _$SwipeActionMeta {
  const _$SwipeActionMeta();
  SwipeAction get save => _$save;
  SwipeAction get skip => _$skip;
  SwipeAction valueOf(String name) => _$valueOf(name);
  BuiltSet<SwipeAction> get values => _$values;
}

abstract class _$SwipeActionMixin {
  // ignore: non_constant_identifier_names
  _$SwipeActionMeta get SwipeAction => const _$SwipeActionMeta();
}

Serializer<SwipeAction> _$swipeActionSerializer = _$SwipeActionSerializer();

class _$SwipeActionSerializer implements PrimitiveSerializer<SwipeAction> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'save': 'save',
    'skip': 'skip',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'save': 'save',
    'skip': 'skip',
  };

  @override
  final Iterable<Type> types = const <Type>[SwipeAction];
  @override
  final String wireName = 'SwipeAction';

  @override
  Object serialize(Serializers serializers, SwipeAction object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SwipeAction deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SwipeAction.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
