// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_state.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SaveState extends SaveState {
  @override
  final bool saved;
  @override
  final int saveCount;

  factory _$SaveState([void Function(SaveStateBuilder)? updates]) =>
      (SaveStateBuilder()..update(updates))._build();

  _$SaveState._({required this.saved, required this.saveCount}) : super._();
  @override
  SaveState rebuild(void Function(SaveStateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SaveStateBuilder toBuilder() => SaveStateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SaveState &&
        saved == other.saved &&
        saveCount == other.saveCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, saved.hashCode);
    _$hash = $jc(_$hash, saveCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SaveState')
          ..add('saved', saved)
          ..add('saveCount', saveCount))
        .toString();
  }
}

class SaveStateBuilder implements Builder<SaveState, SaveStateBuilder> {
  _$SaveState? _$v;

  bool? _saved;
  bool? get saved => _$this._saved;
  set saved(bool? saved) => _$this._saved = saved;

  int? _saveCount;
  int? get saveCount => _$this._saveCount;
  set saveCount(int? saveCount) => _$this._saveCount = saveCount;

  SaveStateBuilder() {
    SaveState._defaults(this);
  }

  SaveStateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _saved = $v.saved;
      _saveCount = $v.saveCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SaveState other) {
    _$v = other as _$SaveState;
  }

  @override
  void update(void Function(SaveStateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SaveState build() => _build();

  _$SaveState _build() {
    final _$result = _$v ??
        _$SaveState._(
          saved: BuiltValueNullFieldError.checkNotNull(
              saved, r'SaveState', 'saved'),
          saveCount: BuiltValueNullFieldError.checkNotNull(
              saveCount, r'SaveState', 'saveCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
