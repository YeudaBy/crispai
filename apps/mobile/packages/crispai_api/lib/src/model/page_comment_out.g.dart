// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_comment_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PageCommentOut extends PageCommentOut {
  @override
  final BuiltList<CommentOut> items;
  @override
  final String? nextCursor;

  factory _$PageCommentOut([void Function(PageCommentOutBuilder)? updates]) =>
      (PageCommentOutBuilder()..update(updates))._build();

  _$PageCommentOut._({required this.items, this.nextCursor}) : super._();
  @override
  PageCommentOut rebuild(void Function(PageCommentOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PageCommentOutBuilder toBuilder() => PageCommentOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PageCommentOut &&
        items == other.items &&
        nextCursor == other.nextCursor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, nextCursor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PageCommentOut')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PageCommentOutBuilder
    implements Builder<PageCommentOut, PageCommentOutBuilder> {
  _$PageCommentOut? _$v;

  ListBuilder<CommentOut>? _items;
  ListBuilder<CommentOut> get items =>
      _$this._items ??= ListBuilder<CommentOut>();
  set items(ListBuilder<CommentOut>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PageCommentOutBuilder() {
    PageCommentOut._defaults(this);
  }

  PageCommentOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PageCommentOut other) {
    _$v = other as _$PageCommentOut;
  }

  @override
  void update(void Function(PageCommentOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PageCommentOut build() => _build();

  _$PageCommentOut _build() {
    _$PageCommentOut _$result;
    try {
      _$result = _$v ??
          _$PageCommentOut._(
            items: items.build(),
            nextCursor: nextCursor,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PageCommentOut', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
