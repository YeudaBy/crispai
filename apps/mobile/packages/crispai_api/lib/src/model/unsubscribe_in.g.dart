// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unsubscribe_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UnsubscribeInWhatEnum _$unsubscribeInWhatEnum_notifications =
    const UnsubscribeInWhatEnum._('notifications');
const UnsubscribeInWhatEnum _$unsubscribeInWhatEnum_announcements =
    const UnsubscribeInWhatEnum._('announcements');

UnsubscribeInWhatEnum _$unsubscribeInWhatEnumValueOf(String name) {
  switch (name) {
    case 'notifications':
      return _$unsubscribeInWhatEnum_notifications;
    case 'announcements':
      return _$unsubscribeInWhatEnum_announcements;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UnsubscribeInWhatEnum> _$unsubscribeInWhatEnumValues =
    BuiltSet<UnsubscribeInWhatEnum>(const <UnsubscribeInWhatEnum>[
  _$unsubscribeInWhatEnum_notifications,
  _$unsubscribeInWhatEnum_announcements,
]);

Serializer<UnsubscribeInWhatEnum> _$unsubscribeInWhatEnumSerializer =
    _$UnsubscribeInWhatEnumSerializer();

class _$UnsubscribeInWhatEnumSerializer
    implements PrimitiveSerializer<UnsubscribeInWhatEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'notifications': 'notifications',
    'announcements': 'announcements',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'notifications': 'notifications',
    'announcements': 'announcements',
  };

  @override
  final Iterable<Type> types = const <Type>[UnsubscribeInWhatEnum];
  @override
  final String wireName = 'UnsubscribeInWhatEnum';

  @override
  Object serialize(Serializers serializers, UnsubscribeInWhatEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UnsubscribeInWhatEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UnsubscribeInWhatEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$UnsubscribeIn extends UnsubscribeIn {
  @override
  final String token;
  @override
  final UnsubscribeInWhatEnum? what;

  factory _$UnsubscribeIn([void Function(UnsubscribeInBuilder)? updates]) =>
      (UnsubscribeInBuilder()..update(updates))._build();

  _$UnsubscribeIn._({required this.token, this.what}) : super._();
  @override
  UnsubscribeIn rebuild(void Function(UnsubscribeInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UnsubscribeInBuilder toBuilder() => UnsubscribeInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UnsubscribeIn && token == other.token && what == other.what;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jc(_$hash, what.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UnsubscribeIn')
          ..add('token', token)
          ..add('what', what))
        .toString();
  }
}

class UnsubscribeInBuilder
    implements Builder<UnsubscribeIn, UnsubscribeInBuilder> {
  _$UnsubscribeIn? _$v;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  UnsubscribeInWhatEnum? _what;
  UnsubscribeInWhatEnum? get what => _$this._what;
  set what(UnsubscribeInWhatEnum? what) => _$this._what = what;

  UnsubscribeInBuilder() {
    UnsubscribeIn._defaults(this);
  }

  UnsubscribeInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _token = $v.token;
      _what = $v.what;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UnsubscribeIn other) {
    _$v = other as _$UnsubscribeIn;
  }

  @override
  void update(void Function(UnsubscribeInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UnsubscribeIn build() => _build();

  _$UnsubscribeIn _build() {
    final _$result = _$v ??
        _$UnsubscribeIn._(
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'UnsubscribeIn', 'token'),
          what: what,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
