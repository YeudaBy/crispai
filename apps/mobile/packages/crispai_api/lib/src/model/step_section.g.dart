// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'step_section.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StepSection extends StepSection {
  @override
  final String id;
  @override
  final String? title;
  @override
  final BuiltList<Step> steps;

  factory _$StepSection([void Function(StepSectionBuilder)? updates]) =>
      (StepSectionBuilder()..update(updates))._build();

  _$StepSection._({required this.id, this.title, required this.steps})
      : super._();
  @override
  StepSection rebuild(void Function(StepSectionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StepSectionBuilder toBuilder() => StepSectionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StepSection &&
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
    return (newBuiltValueToStringHelper(r'StepSection')
          ..add('id', id)
          ..add('title', title)
          ..add('steps', steps))
        .toString();
  }
}

class StepSectionBuilder implements Builder<StepSection, StepSectionBuilder> {
  _$StepSection? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ListBuilder<Step>? _steps;
  ListBuilder<Step> get steps => _$this._steps ??= ListBuilder<Step>();
  set steps(ListBuilder<Step>? steps) => _$this._steps = steps;

  StepSectionBuilder() {
    StepSection._defaults(this);
  }

  StepSectionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _title = $v.title;
      _steps = $v.steps.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StepSection other) {
    _$v = other as _$StepSection;
  }

  @override
  void update(void Function(StepSectionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StepSection build() => _build();

  _$StepSection _build() {
    _$StepSection _$result;
    try {
      _$result = _$v ??
          _$StepSection._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'StepSection', 'id'),
            title: title,
            steps: steps.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'steps';
        steps.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'StepSection', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
