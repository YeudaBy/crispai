// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accepted.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AcceptedStatusEnum _$acceptedStatusEnum_accepted =
    const AcceptedStatusEnum._('accepted');

AcceptedStatusEnum _$acceptedStatusEnumValueOf(String name) {
  switch (name) {
    case 'accepted':
      return _$acceptedStatusEnum_accepted;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AcceptedStatusEnum> _$acceptedStatusEnumValues =
    BuiltSet<AcceptedStatusEnum>(const <AcceptedStatusEnum>[
  _$acceptedStatusEnum_accepted,
]);

Serializer<AcceptedStatusEnum> _$acceptedStatusEnumSerializer =
    _$AcceptedStatusEnumSerializer();

class _$AcceptedStatusEnumSerializer
    implements PrimitiveSerializer<AcceptedStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'accepted': 'accepted',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'accepted': 'accepted',
  };

  @override
  final Iterable<Type> types = const <Type>[AcceptedStatusEnum];
  @override
  final String wireName = 'AcceptedStatusEnum';

  @override
  Object serialize(Serializers serializers, AcceptedStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AcceptedStatusEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AcceptedStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Accepted extends Accepted {
  @override
  final AcceptedStatusEnum? status;

  factory _$Accepted([void Function(AcceptedBuilder)? updates]) =>
      (AcceptedBuilder()..update(updates))._build();

  _$Accepted._({this.status}) : super._();
  @override
  Accepted rebuild(void Function(AcceptedBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AcceptedBuilder toBuilder() => AcceptedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Accepted && status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Accepted')..add('status', status))
        .toString();
  }
}

class AcceptedBuilder implements Builder<Accepted, AcceptedBuilder> {
  _$Accepted? _$v;

  AcceptedStatusEnum? _status;
  AcceptedStatusEnum? get status => _$this._status;
  set status(AcceptedStatusEnum? status) => _$this._status = status;

  AcceptedBuilder() {
    Accepted._defaults(this);
  }

  AcceptedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Accepted other) {
    _$v = other as _$Accepted;
  }

  @override
  void update(void Function(AcceptedBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Accepted build() => _build();

  _$Accepted _build() {
    final _$result = _$v ??
        _$Accepted._(
          status: status,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
