// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'step.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Step extends Step {
  @override
  final String id;
  @override
  final String text;
  @override
  final MediaRef? media;
  @override
  final String? temperatureC;
  @override
  final String? temperatureF;
  @override
  final BuiltList<Timer> timers;
  @override
  final BuiltList<String> ingredientIds;

  factory _$Step([void Function(StepBuilder)? updates]) =>
      (StepBuilder()..update(updates))._build();

  _$Step._(
      {required this.id,
      required this.text,
      this.media,
      this.temperatureC,
      this.temperatureF,
      required this.timers,
      required this.ingredientIds})
      : super._();
  @override
  Step rebuild(void Function(StepBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StepBuilder toBuilder() => StepBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Step &&
        id == other.id &&
        text == other.text &&
        media == other.media &&
        temperatureC == other.temperatureC &&
        temperatureF == other.temperatureF &&
        timers == other.timers &&
        ingredientIds == other.ingredientIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jc(_$hash, media.hashCode);
    _$hash = $jc(_$hash, temperatureC.hashCode);
    _$hash = $jc(_$hash, temperatureF.hashCode);
    _$hash = $jc(_$hash, timers.hashCode);
    _$hash = $jc(_$hash, ingredientIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Step')
          ..add('id', id)
          ..add('text', text)
          ..add('media', media)
          ..add('temperatureC', temperatureC)
          ..add('temperatureF', temperatureF)
          ..add('timers', timers)
          ..add('ingredientIds', ingredientIds))
        .toString();
  }
}

class StepBuilder implements Builder<Step, StepBuilder> {
  _$Step? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  MediaRefBuilder? _media;
  MediaRefBuilder get media => _$this._media ??= MediaRefBuilder();
  set media(MediaRefBuilder? media) => _$this._media = media;

  String? _temperatureC;
  String? get temperatureC => _$this._temperatureC;
  set temperatureC(String? temperatureC) => _$this._temperatureC = temperatureC;

  String? _temperatureF;
  String? get temperatureF => _$this._temperatureF;
  set temperatureF(String? temperatureF) => _$this._temperatureF = temperatureF;

  ListBuilder<Timer>? _timers;
  ListBuilder<Timer> get timers => _$this._timers ??= ListBuilder<Timer>();
  set timers(ListBuilder<Timer>? timers) => _$this._timers = timers;

  ListBuilder<String>? _ingredientIds;
  ListBuilder<String> get ingredientIds =>
      _$this._ingredientIds ??= ListBuilder<String>();
  set ingredientIds(ListBuilder<String>? ingredientIds) =>
      _$this._ingredientIds = ingredientIds;

  StepBuilder() {
    Step._defaults(this);
  }

  StepBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _text = $v.text;
      _media = $v.media?.toBuilder();
      _temperatureC = $v.temperatureC;
      _temperatureF = $v.temperatureF;
      _timers = $v.timers.toBuilder();
      _ingredientIds = $v.ingredientIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Step other) {
    _$v = other as _$Step;
  }

  @override
  void update(void Function(StepBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Step build() => _build();

  _$Step _build() {
    _$Step _$result;
    try {
      _$result = _$v ??
          _$Step._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'Step', 'id'),
            text: BuiltValueNullFieldError.checkNotNull(text, r'Step', 'text'),
            media: _media?.build(),
            temperatureC: temperatureC,
            temperatureF: temperatureF,
            timers: timers.build(),
            ingredientIds: ingredientIds.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'media';
        _media?.build();

        _$failedField = 'timers';
        timers.build();
        _$failedField = 'ingredientIds';
        ingredientIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'Step', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
