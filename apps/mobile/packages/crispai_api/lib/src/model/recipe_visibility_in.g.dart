// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_visibility_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecipeVisibilityIn extends RecipeVisibilityIn {
  @override
  final Visibility visibility;

  factory _$RecipeVisibilityIn(
          [void Function(RecipeVisibilityInBuilder)? updates]) =>
      (RecipeVisibilityInBuilder()..update(updates))._build();

  _$RecipeVisibilityIn._({required this.visibility}) : super._();
  @override
  RecipeVisibilityIn rebuild(
          void Function(RecipeVisibilityInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecipeVisibilityInBuilder toBuilder() =>
      RecipeVisibilityInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecipeVisibilityIn && visibility == other.visibility;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, visibility.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecipeVisibilityIn')
          ..add('visibility', visibility))
        .toString();
  }
}

class RecipeVisibilityInBuilder
    implements Builder<RecipeVisibilityIn, RecipeVisibilityInBuilder> {
  _$RecipeVisibilityIn? _$v;

  Visibility? _visibility;
  Visibility? get visibility => _$this._visibility;
  set visibility(Visibility? visibility) => _$this._visibility = visibility;

  RecipeVisibilityInBuilder() {
    RecipeVisibilityIn._defaults(this);
  }

  RecipeVisibilityInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _visibility = $v.visibility;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecipeVisibilityIn other) {
    _$v = other as _$RecipeVisibilityIn;
  }

  @override
  void update(void Function(RecipeVisibilityInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecipeVisibilityIn build() => _build();

  _$RecipeVisibilityIn _build() {
    final _$result = _$v ??
        _$RecipeVisibilityIn._(
          visibility: BuiltValueNullFieldError.checkNotNull(
              visibility, r'RecipeVisibilityIn', 'visibility'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
