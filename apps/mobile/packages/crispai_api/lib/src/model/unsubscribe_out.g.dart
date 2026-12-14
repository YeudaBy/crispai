// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unsubscribe_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UnsubscribeOutWhatEnum _$unsubscribeOutWhatEnum_notifications =
    const UnsubscribeOutWhatEnum._('notifications');
const UnsubscribeOutWhatEnum _$unsubscribeOutWhatEnum_announcements =
    const UnsubscribeOutWhatEnum._('announcements');

UnsubscribeOutWhatEnum _$unsubscribeOutWhatEnumValueOf(String name) {
  switch (name) {
    case 'notifications':
      return _$unsubscribeOutWhatEnum_notifications;
    case 'announcements':
      return _$unsubscribeOutWhatEnum_announcements;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UnsubscribeOutWhatEnum> _$unsubscribeOutWhatEnumValues =
    BuiltSet<UnsubscribeOutWhatEnum>(const <UnsubscribeOutWhatEnum>[
  _$unsubscribeOutWhatEnum_notifications,
  _$unsubscribeOutWhatEnum_announcements,
]);

Serializer<UnsubscribeOutWhatEnum> _$unsubscribeOutWhatEnumSerializer =
    _$UnsubscribeOutWhatEnumSerializer();

class _$UnsubscribeOutWhatEnumSerializer
    implements PrimitiveSerializer<UnsubscribeOutWhatEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'notifications': 'notifications',
    'announcements': 'announcements',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'notifications': 'notifications',
    'announcements': 'announcements',
  };

  @override
  final Iterable<Type> types = const <Type>[UnsubscribeOutWhatEnum];
  @override
  final String wireName = 'UnsubscribeOutWhatEnum';

  @override
  Object serialize(Serializers serializers, UnsubscribeOutWhatEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UnsubscribeOutWhatEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UnsubscribeOutWhatEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$UnsubscribeOut extends UnsubscribeOut {
  @override
  final UnsubscribeOutWhatEnum what;

  factory _$UnsubscribeOut([void Function(UnsubscribeOutBuilder)? updates]) =>
      (UnsubscribeOutBuilder()..update(updates))._build();

  _$UnsubscribeOut._({required this.what}) : super._();
  @override
  UnsubscribeOut rebuild(void Function(UnsubscribeOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UnsubscribeOutBuilder toBuilder() => UnsubscribeOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UnsubscribeOut && what == other.what;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, what.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UnsubscribeOut')..add('what', what))
        .toString();
  }
}

class UnsubscribeOutBuilder
    implements Builder<UnsubscribeOut, UnsubscribeOutBuilder> {
  _$UnsubscribeOut? _$v;

  UnsubscribeOutWhatEnum? _what;
  UnsubscribeOutWhatEnum? get what => _$this._what;
  set what(UnsubscribeOutWhatEnum? what) => _$this._what = what;

  UnsubscribeOutBuilder() {
    UnsubscribeOut._defaults(this);
  }

  UnsubscribeOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _what = $v.what;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UnsubscribeOut other) {
    _$v = other as _$UnsubscribeOut;
  }

  @override
  void update(void Function(UnsubscribeOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UnsubscribeOut build() => _build();

  _$UnsubscribeOut _build() {
    final _$result = _$v ??
        _$UnsubscribeOut._(
          what: BuiltValueNullFieldError.checkNotNull(
              what, r'UnsubscribeOut', 'what'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
