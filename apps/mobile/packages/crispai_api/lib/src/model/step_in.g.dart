// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'step_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const StepInTimeKindEnum _$stepInTimeKindEnum_prep =
    const StepInTimeKindEnum._('prep');
const StepInTimeKindEnum _$stepInTimeKindEnum_cook =
    const StepInTimeKindEnum._('cook');
const StepInTimeKindEnum _$stepInTimeKindEnum_rest =
    const StepInTimeKindEnum._('rest');

StepInTimeKindEnum _$stepInTimeKindEnumValueOf(String name) {
  switch (name) {
    case 'prep':
      return _$stepInTimeKindEnum_prep;
    case 'cook':
      return _$stepInTimeKindEnum_cook;
    case 'rest':
      return _$stepInTimeKindEnum_rest;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<StepInTimeKindEnum> _$stepInTimeKindEnumValues =
    BuiltSet<StepInTimeKindEnum>(const <StepInTimeKindEnum>[
  _$stepInTimeKindEnum_prep,
  _$stepInTimeKindEnum_cook,
  _$stepInTimeKindEnum_rest,
]);

Serializer<StepInTimeKindEnum> _$stepInTimeKindEnumSerializer =
    _$StepInTimeKindEnumSerializer();

class _$StepInTimeKindEnumSerializer
    implements PrimitiveSerializer<StepInTimeKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'prep': 'prep',
    'cook': 'cook',
    'rest': 'rest',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'prep': 'prep',
    'cook': 'cook',
    'rest': 'rest',
  };

  @override
  final Iterable<Type> types = const <Type>[StepInTimeKindEnum];
  @override
  final String wireName = 'StepInTimeKindEnum';

  @override
  Object serialize(Serializers serializers, StepInTimeKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  StepInTimeKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      StepInTimeKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$StepIn extends StepIn {
  @override
  final IngredientLineInId? id;
  @override
  final String text;
  @override
  final String? mediaId;
  @override
  final TemperatureC? temperatureC;
  @override
  final int? minutes;
  @override
  final StepInTimeKindEnum? timeKind;
  @override
  final BuiltList<TimerIn>? timers;
  @override
  final BuiltList<StepInIngredientIdsInner>? ingredientIds;

  factory _$StepIn([void Function(StepInBuilder)? updates]) =>
      (StepInBuilder()..update(updates))._build();

  _$StepIn._(
      {this.id,
      required this.text,
      this.mediaId,
      this.temperatureC,
      this.minutes,
      this.timeKind,
      this.timers,
      this.ingredientIds})
      : super._();
  @override
  StepIn rebuild(void Function(StepInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StepInBuilder toBuilder() => StepInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StepIn &&
        id == other.id &&
        text == other.text &&
        mediaId == other.mediaId &&
        temperatureC == other.temperatureC &&
        minutes == other.minutes &&
        timeKind == other.timeKind &&
        timers == other.timers &&
        ingredientIds == other.ingredientIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jc(_$hash, mediaId.hashCode);
    _$hash = $jc(_$hash, temperatureC.hashCode);
    _$hash = $jc(_$hash, minutes.hashCode);
    _$hash = $jc(_$hash, timeKind.hashCode);
    _$hash = $jc(_$hash, timers.hashCode);
    _$hash = $jc(_$hash, ingredientIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StepIn')
          ..add('id', id)
          ..add('text', text)
          ..add('mediaId', mediaId)
          ..add('temperatureC', temperatureC)
          ..add('minutes', minutes)
          ..add('timeKind', timeKind)
          ..add('timers', timers)
          ..add('ingredientIds', ingredientIds))
        .toString();
  }
}

class StepInBuilder implements Builder<StepIn, StepInBuilder> {
  _$StepIn? _$v;

  IngredientLineInIdBuilder? _id;
  IngredientLineInIdBuilder get id =>
      _$this._id ??= IngredientLineInIdBuilder();
  set id(IngredientLineInIdBuilder? id) => _$this._id = id;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  String? _mediaId;
  String? get mediaId => _$this._mediaId;
  set mediaId(String? mediaId) => _$this._mediaId = mediaId;

  TemperatureCBuilder? _temperatureC;
  TemperatureCBuilder get temperatureC =>
      _$this._temperatureC ??= TemperatureCBuilder();
  set temperatureC(TemperatureCBuilder? temperatureC) =>
      _$this._temperatureC = temperatureC;

  int? _minutes;
  int? get minutes => _$this._minutes;
  set minutes(int? minutes) => _$this._minutes = minutes;

  StepInTimeKindEnum? _timeKind;
  StepInTimeKindEnum? get timeKind => _$this._timeKind;
  set timeKind(StepInTimeKindEnum? timeKind) => _$this._timeKind = timeKind;

  ListBuilder<TimerIn>? _timers;
  ListBuilder<TimerIn> get timers => _$this._timers ??= ListBuilder<TimerIn>();
  set timers(ListBuilder<TimerIn>? timers) => _$this._timers = timers;

  ListBuilder<StepInIngredientIdsInner>? _ingredientIds;
  ListBuilder<StepInIngredientIdsInner> get ingredientIds =>
      _$this._ingredientIds ??= ListBuilder<StepInIngredientIdsInner>();
  set ingredientIds(ListBuilder<StepInIngredientIdsInner>? ingredientIds) =>
      _$this._ingredientIds = ingredientIds;

  StepInBuilder() {
    StepIn._defaults(this);
  }

  StepInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id?.toBuilder();
      _text = $v.text;
      _mediaId = $v.mediaId;
      _temperatureC = $v.temperatureC?.toBuilder();
      _minutes = $v.minutes;
      _timeKind = $v.timeKind;
      _timers = $v.timers?.toBuilder();
      _ingredientIds = $v.ingredientIds?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StepIn other) {
    _$v = other as _$StepIn;
  }

  @override
  void update(void Function(StepInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StepIn build() => _build();

  _$StepIn _build() {
    _$StepIn _$result;
    try {
      _$result = _$v ??
          _$StepIn._(
            id: _id?.build(),
            text:
                BuiltValueNullFieldError.checkNotNull(text, r'StepIn', 'text'),
            mediaId: mediaId,
            temperatureC: _temperatureC?.build(),
            minutes: minutes,
            timeKind: timeKind,
            timers: _timers?.build(),
            ingredientIds: _ingredientIds?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'id';
        _id?.build();

        _$failedField = 'temperatureC';
        _temperatureC?.build();

        _$failedField = 'timers';
        _timers?.build();
        _$failedField = 'ingredientIds';
        _ingredientIds?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'StepIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
