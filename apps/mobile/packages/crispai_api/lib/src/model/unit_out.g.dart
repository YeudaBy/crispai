// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unit_out.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UnitOut extends UnitOut {
  @override
  final String code;
  @override
  final Dimension dimension;
  @override
  final UnitSystem system;
  @override
  final String? toBaseFactor;
  @override
  final String name;
  @override
  final String namePlural;
  @override
  final BuiltList<String> aliases;

  factory _$UnitOut([void Function(UnitOutBuilder)? updates]) =>
      (UnitOutBuilder()..update(updates))._build();

  _$UnitOut._(
      {required this.code,
      required this.dimension,
      required this.system,
      this.toBaseFactor,
      required this.name,
      required this.namePlural,
      required this.aliases})
      : super._();
  @override
  UnitOut rebuild(void Function(UnitOutBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UnitOutBuilder toBuilder() => UnitOutBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UnitOut &&
        code == other.code &&
        dimension == other.dimension &&
        system == other.system &&
        toBaseFactor == other.toBaseFactor &&
        name == other.name &&
        namePlural == other.namePlural &&
        aliases == other.aliases;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, dimension.hashCode);
    _$hash = $jc(_$hash, system.hashCode);
    _$hash = $jc(_$hash, toBaseFactor.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, namePlural.hashCode);
    _$hash = $jc(_$hash, aliases.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UnitOut')
          ..add('code', code)
          ..add('dimension', dimension)
          ..add('system', system)
          ..add('toBaseFactor', toBaseFactor)
          ..add('name', name)
          ..add('namePlural', namePlural)
          ..add('aliases', aliases))
        .toString();
  }
}

class UnitOutBuilder implements Builder<UnitOut, UnitOutBuilder> {
  _$UnitOut? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  Dimension? _dimension;
  Dimension? get dimension => _$this._dimension;
  set dimension(Dimension? dimension) => _$this._dimension = dimension;

  UnitSystem? _system;
  UnitSystem? get system => _$this._system;
  set system(UnitSystem? system) => _$this._system = system;

  String? _toBaseFactor;
  String? get toBaseFactor => _$this._toBaseFactor;
  set toBaseFactor(String? toBaseFactor) => _$this._toBaseFactor = toBaseFactor;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _namePlural;
  String? get namePlural => _$this._namePlural;
  set namePlural(String? namePlural) => _$this._namePlural = namePlural;

  ListBuilder<String>? _aliases;
  ListBuilder<String> get aliases => _$this._aliases ??= ListBuilder<String>();
  set aliases(ListBuilder<String>? aliases) => _$this._aliases = aliases;

  UnitOutBuilder() {
    UnitOut._defaults(this);
  }

  UnitOutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _dimension = $v.dimension;
      _system = $v.system;
      _toBaseFactor = $v.toBaseFactor;
      _name = $v.name;
      _namePlural = $v.namePlural;
      _aliases = $v.aliases.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UnitOut other) {
    _$v = other as _$UnitOut;
  }

  @override
  void update(void Function(UnitOutBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UnitOut build() => _build();

  _$UnitOut _build() {
    _$UnitOut _$result;
    try {
      _$result = _$v ??
          _$UnitOut._(
            code:
                BuiltValueNullFieldError.checkNotNull(code, r'UnitOut', 'code'),
            dimension: BuiltValueNullFieldError.checkNotNull(
                dimension, r'UnitOut', 'dimension'),
            system: BuiltValueNullFieldError.checkNotNull(
                system, r'UnitOut', 'system'),
            toBaseFactor: toBaseFactor,
            name:
                BuiltValueNullFieldError.checkNotNull(name, r'UnitOut', 'name'),
            namePlural: BuiltValueNullFieldError.checkNotNull(
                namePlural, r'UnitOut', 'namePlural'),
            aliases: aliases.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'aliases';
        aliases.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UnitOut', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
