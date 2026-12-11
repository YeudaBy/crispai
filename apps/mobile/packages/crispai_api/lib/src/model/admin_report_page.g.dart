// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_report_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminReportPage extends AdminReportPage {
  @override
  final BuiltList<AdminReport> items;
  @override
  final int total;
  @override
  final int page;
  @override
  final int pageSize;

  factory _$AdminReportPage([void Function(AdminReportPageBuilder)? updates]) =>
      (AdminReportPageBuilder()..update(updates))._build();

  _$AdminReportPage._(
      {required this.items,
      required this.total,
      required this.page,
      required this.pageSize})
      : super._();
  @override
  AdminReportPage rebuild(void Function(AdminReportPageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminReportPageBuilder toBuilder() => AdminReportPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminReportPage &&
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
    return (newBuiltValueToStringHelper(r'AdminReportPage')
          ..add('items', items)
          ..add('total', total)
          ..add('page', page)
          ..add('pageSize', pageSize))
        .toString();
  }
}

class AdminReportPageBuilder
    implements Builder<AdminReportPage, AdminReportPageBuilder> {
  _$AdminReportPage? _$v;

  ListBuilder<AdminReport>? _items;
  ListBuilder<AdminReport> get items =>
      _$this._items ??= ListBuilder<AdminReport>();
  set items(ListBuilder<AdminReport>? items) => _$this._items = items;

  int? _total;
  int? get total => _$this._total;
  set total(int? total) => _$this._total = total;

  int? _page;
  int? get page => _$this._page;
  set page(int? page) => _$this._page = page;

  int? _pageSize;
  int? get pageSize => _$this._pageSize;
  set pageSize(int? pageSize) => _$this._pageSize = pageSize;

  AdminReportPageBuilder() {
    AdminReportPage._defaults(this);
  }

  AdminReportPageBuilder get _$this {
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
  void replace(AdminReportPage other) {
    _$v = other as _$AdminReportPage;
  }

  @override
  void update(void Function(AdminReportPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminReportPage build() => _build();

  _$AdminReportPage _build() {
    _$AdminReportPage _$result;
    try {
      _$result = _$v ??
          _$AdminReportPage._(
            items: items.build(),
            total: BuiltValueNullFieldError.checkNotNull(
                total, r'AdminReportPage', 'total'),
            page: BuiltValueNullFieldError.checkNotNull(
                page, r'AdminReportPage', 'page'),
            pageSize: BuiltValueNullFieldError.checkNotNull(
                pageSize, r'AdminReportPage', 'pageSize'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AdminReportPage', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
