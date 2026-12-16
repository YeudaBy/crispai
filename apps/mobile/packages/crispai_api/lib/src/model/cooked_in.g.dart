// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cooked_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CookedIn extends CookedIn {
  @override
  final String? note;
  @override
  final String? mediaId;
  @override
  final BuiltList<String>? mediaIds;
  @override
  final int? stars;

  factory _$CookedIn([void Function(CookedInBuilder)? updates]) =>
      (CookedInBuilder()..update(updates))._build();

  _$CookedIn._({this.note, this.mediaId, this.mediaIds, this.stars})
      : super._();
  @override
  CookedIn rebuild(void Function(CookedInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CookedInBuilder toBuilder() => CookedInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CookedIn &&
        note == other.note &&
        mediaId == other.mediaId &&
        mediaIds == other.mediaIds &&
        stars == other.stars;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, mediaId.hashCode);
    _$hash = $jc(_$hash, mediaIds.hashCode);
    _$hash = $jc(_$hash, stars.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CookedIn')
          ..add('note', note)
          ..add('mediaId', mediaId)
          ..add('mediaIds', mediaIds)
          ..add('stars', stars))
        .toString();
  }
}

class CookedInBuilder implements Builder<CookedIn, CookedInBuilder> {
  _$CookedIn? _$v;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  String? _mediaId;
  String? get mediaId => _$this._mediaId;
  set mediaId(String? mediaId) => _$this._mediaId = mediaId;

  ListBuilder<String>? _mediaIds;
  ListBuilder<String> get mediaIds =>
      _$this._mediaIds ??= ListBuilder<String>();
  set mediaIds(ListBuilder<String>? mediaIds) => _$this._mediaIds = mediaIds;

  int? _stars;
  int? get stars => _$this._stars;
  set stars(int? stars) => _$this._stars = stars;

  CookedInBuilder() {
    CookedIn._defaults(this);
  }

  CookedInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _note = $v.note;
      _mediaId = $v.mediaId;
      _mediaIds = $v.mediaIds?.toBuilder();
      _stars = $v.stars;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CookedIn other) {
    _$v = other as _$CookedIn;
  }

  @override
  void update(void Function(CookedInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CookedIn build() => _build();

  _$CookedIn _build() {
    _$CookedIn _$result;
    try {
      _$result = _$v ??
          _$CookedIn._(
            note: note,
            mediaId: mediaId,
            mediaIds: _mediaIds?.build(),
            stars: stars,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'mediaIds';
        _mediaIds?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CookedIn', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
