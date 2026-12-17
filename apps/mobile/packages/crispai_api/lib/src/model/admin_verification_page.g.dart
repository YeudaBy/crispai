// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_verification_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminVerificationPage extends AdminVerificationPage {
  @override
  final BuiltList<AdminVerification> items;
  @override
  final int total;
  @override
  final int page;
  @override
  final int pageSize;

  factory _$AdminVerificationPage(
          [void Function(AdminVerificationPageBuilder)? updates]) =>
      (AdminVerificationPageBuilder()..update(updates))._build();

  _$AdminVerificationPage._(
      {required this.items,
      required this.total,
      required this.page,
      required this.pageSize})
      : super._();
  @override
  AdminVerificationPage rebuild(
          void Function(AdminVerificationPageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminVerificationPageBuilder toBuilder() =>
      AdminVerificationPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminVerificationPage &&
        items == other.items &&
        total == other.total &&
        page == other.page &&
        pageSize == other.pageSize;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, total.hashCode);
    _$hash = $jc(_$hash, page.hashCode);
    _$hash = $jc(_$hash, pageSize.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminVerificationPage')
          ..add('items', items)
          ..add('total', total)
          ..add('page', page)
          ..add('pageSize', pageSize))
        .toString();
  }
}

class AdminVerificationPageBuilder
    implements Builder<AdminVerificationPage, AdminVerificationPageBuilder> {
  _$AdminVerificationPage? _$v;

  ListBuilder<AdminVerification>? _items;
  ListBuilder<AdminVerification> get items =>
      _$this._items ??= ListBuilder<AdminVerification>();
  set items(ListBuilder<AdminVerification>? items) => _$this._items = items;

  int? _total;
  int? get total => _$this._total;
  set total(int? total) => _$this._total = total;

  int? _page;
  int? get page => _$this._page;
  set page(int? page) => _$this._page = page;

  int? _pageSize;
  int? get pageSize => _$this._pageSize;
  set pageSize(int? pageSize) => _$this._pageSize = pageSize;

  AdminVerificationPageBuilder() {
    AdminVerificationPage._defaults(this);
  }

  AdminVerificationPageBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _total = $v.total;
      _page = $v.page;
      _pageSize = $v.pageSize;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminVerificationPage other) {
    _$v = other as _$AdminVerificationPage;
  }

  @override
  void update(void Function(AdminVerificationPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminVerificationPage build() => _build();

  _$AdminVerificationPage _build() {
    _$AdminVerificationPage _$result;
    try {
      _$result = _$v ??
          _$AdminVerificationPage._(
            items: items.build(),
            total: BuiltValueNullFieldError.checkNotNull(
                total, r'AdminVerificationPage', 'total'),
            page: BuiltValueNullFieldError.checkNotNull(
                page, r'AdminVerificationPage', 'page'),
            pageSize: BuiltValueNullFieldError.checkNotNull(
                pageSize, r'AdminVerificationPage', 'pageSize'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AdminVerificationPage', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
