// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resolve_action.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ResolveAction _$hide_ = const ResolveAction._('hide_');
const ResolveAction _$none = const ResolveAction._('none');

ResolveAction _$valueOf(String name) {
  switch (name) {
    case 'hide_':
      return _$hide_;
    case 'none':
      return _$none;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ResolveAction> _$values =
    BuiltSet<ResolveAction>(const <ResolveAction>[
  _$hide_,
  _$none,
]);

class _$ResolveActionMeta {
  const _$ResolveActionMeta();
  ResolveAction get hide_ => _$hide_;
  ResolveAction get none => _$none;
  ResolveAction valueOf(String name) => _$valueOf(name);
  BuiltSet<ResolveAction> get values => _$values;
}

abstract class _$ResolveActionMixin {
  // ignore: non_constant_identifier_names
  _$ResolveActionMeta get ResolveAction => const _$ResolveActionMeta();
}

Serializer<ResolveAction> _$resolveActionSerializer =
    _$ResolveActionSerializer();

class _$ResolveActionSerializer implements PrimitiveSerializer<ResolveAction> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'hide_': 'hide',
    'none': 'none',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'hide': 'hide_',
    'none': 'none',
  };

  @override
  final Iterable<Type> types = const <Type>[ResolveAction];
  @override
  final String wireName = 'ResolveAction';

  @override
  Object serialize(Serializers serializers, ResolveAction object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ResolveAction deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ResolveAction.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
