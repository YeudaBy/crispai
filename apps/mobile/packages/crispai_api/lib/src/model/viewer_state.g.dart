// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'viewer_state.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ViewerState extends ViewerState {
  @override
  final bool canEdit;
  @override
  final bool? liked;
  @override
  final bool? saved;
  @override
  final int? rating;

  factory _$ViewerState([void Function(ViewerStateBuilder)? updates]) =>
      (ViewerStateBuilder()..update(updates))._build();

  _$ViewerState._({required this.canEdit, this.liked, this.saved, this.rating})
      : super._();
  @override
  ViewerState rebuild(void Function(ViewerStateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ViewerStateBuilder toBuilder() => ViewerStateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ViewerState &&
        canEdit == other.canEdit &&
        liked == other.liked &&
        saved == other.saved &&
        rating == other.rating;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, canEdit.hashCode);
    _$hash = $jc(_$hash, liked.hashCode);
    _$hash = $jc(_$hash, saved.hashCode);
    _$hash = $jc(_$hash, rating.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ViewerState')
          ..add('canEdit', canEdit)
          ..add('liked', liked)
          ..add('saved', saved)
          ..add('rating', rating))
        .toString();
  }
}

class ViewerStateBuilder implements Builder<ViewerState, ViewerStateBuilder> {
  _$ViewerState? _$v;

  bool? _canEdit;
  bool? get canEdit => _$this._canEdit;
  set canEdit(bool? canEdit) => _$this._canEdit = canEdit;

  bool? _liked;
  bool? get liked => _$this._liked;
  set liked(bool? liked) => _$this._liked = liked;

  bool? _saved;
  bool? get saved => _$this._saved;
  set saved(bool? saved) => _$this._saved = saved;

  int? _rating;
  int? get rating => _$this._rating;
  set rating(int? rating) => _$this._rating = rating;

  ViewerStateBuilder() {
    ViewerState._defaults(this);
  }

  ViewerStateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _canEdit = $v.canEdit;
      _liked = $v.liked;
      _saved = $v.saved;
      _rating = $v.rating;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ViewerState other) {
    _$v = other as _$ViewerState;
  }

  @override
  void update(void Function(ViewerStateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ViewerState build() => _build();

  _$ViewerState _build() {
    final _$result = _$v ??
        _$ViewerState._(
          canEdit: BuiltValueNullFieldError.checkNotNull(
              canEdit, r'ViewerState', 'canEdit'),
          liked: liked,
          saved: saved,
          rating: rating,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
