// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approve_suggestion_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ApproveSuggestionIn extends ApproveSuggestionIn {
  @override
  final String? nameHe;
  @override
  final String? nameEn;
  @override
  final String? category;
  @override
  final String? parentId;

  factory _$ApproveSuggestionIn(
          [void Function(ApproveSuggestionInBuilder)? updates]) =>
      (ApproveSuggestionInBuilder()..update(updates))._build();

  _$ApproveSuggestionIn._(
      {this.nameHe, this.nameEn, this.category, this.parentId})
      : super._();
  @override
  ApproveSuggestionIn rebuild(
          void Function(ApproveSuggestionInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ApproveSuggestionInBuilder toBuilder() =>
      ApproveSuggestionInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ApproveSuggestionIn &&
        nameHe == other.nameHe &&
        nameEn == other.nameEn &&
        category == other.category &&
        parentId == other.parentId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, nameHe.hashCode);
    _$hash = $jc(_$hash, nameEn.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, parentId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ApproveSuggestionIn')
          ..add('nameHe', nameHe)
          ..add('nameEn', nameEn)
          ..add('category', category)
          ..add('parentId', parentId))
        .toString();
  }
}

class ApproveSuggestionInBuilder
    implements Builder<ApproveSuggestionIn, ApproveSuggestionInBuilder> {
  _$ApproveSuggestionIn? _$v;

  String? _nameHe;
  String? get nameHe => _$this._nameHe;
  set nameHe(String? nameHe) => _$this._nameHe = nameHe;

  String? _nameEn;
  String? get nameEn => _$this._nameEn;
  set nameEn(String? nameEn) => _$this._nameEn = nameEn;

  String? _category;
  String? get category => _$this._category;
  set category(String? category) => _$this._category = category;

  String? _parentId;
  String? get parentId => _$this._parentId;
  set parentId(String? parentId) => _$this._parentId = parentId;

  ApproveSuggestionInBuilder() {
    ApproveSuggestionIn._defaults(this);
  }

  ApproveSuggestionInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _nameHe = $v.nameHe;
      _nameEn = $v.nameEn;
      _category = $v.category;
      _parentId = $v.parentId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ApproveSuggestionIn other) {
    _$v = other as _$ApproveSuggestionIn;
  }

  @override
  void update(void Function(ApproveSuggestionInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ApproveSuggestionIn build() => _build();

  _$ApproveSuggestionIn _build() {
    final _$result = _$v ??
        _$ApproveSuggestionIn._(
          nameHe: nameHe,
          nameEn: nameEn,
          category: category,
          parentId: parentId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
