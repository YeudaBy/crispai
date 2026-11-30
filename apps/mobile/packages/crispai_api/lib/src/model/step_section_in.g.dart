// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'step_section_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StepSectionIn extends StepSectionIn {
  @override
  final IngredientLineInId? id;
  @override
  final String? title;
  @override
  final BuiltList<StepIn>? steps;

  factory _$StepSectionIn([void Function(StepSectionInBuilder)? updates]) =>
      (StepSectionInBuilder()..update(updates))._build();

  _$StepSectionIn._({this.id, this.title, this.steps}) : super._();
  @override
  StepSectionIn rebuild(void Function(StepSectionInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StepSectionInBuilder toBuilder() => StepSectionInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StepSectionIn &&
        id == other.id &&
        title == other.title &&
        steps == other.steps;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, steps.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StepSectionIn')
          ..add('id', id)
          ..add('title', title)
          ..add('steps', steps))
        .toString();
  }
}

class StepSectionInBuilder
    implements Builder<StepSectionIn, StepSectionInBuilder> {
  _$StepSectionIn? _$v;

  IngredientLineInIdBuilder? _id;
  IngredientLineInIdBuilder get id =>
      _$this._id ??= IngredientLineInIdBuilder();
  set id(IngredientLineInIdBuilder? id) => _$this._id = id;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ListBuilder<StepIn>? _steps;
  ListBuilder<StepIn> get steps => _$this._steps ??= ListBuilder<StepIn>();
  set steps(ListBuilder<StepIn>? steps) => _$this._steps = steps;

  StepSectionInBuilder() {
    StepSectionIn._defaults(this);
  }

  StepSectionInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id?.toBuilder();
      _title = $v.title;
      _steps = $v.steps?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StepSectionIn other) {
    _$v = other as _$StepSectionIn;
  }

  @override
  void update(void Function(StepSectionInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StepSectionIn build() => _build();

  _$StepSectionIn _build() {
    _$StepSectionIn _$result;
    try {
      _$result = _$v ??
          _$StepSectionIn._(
            id: _id?.build(),
            title: title,
            steps: _steps?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'id';
        _id?.build();

        _$failedField = 'steps';
        _steps?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'StepSectionIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
