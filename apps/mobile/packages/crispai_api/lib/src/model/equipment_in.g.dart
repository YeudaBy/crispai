// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'equipment_in.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EquipmentIn extends EquipmentIn {
  @override
  final String name;
  @override
  final String? equipmentId;

  factory _$EquipmentIn([void Function(EquipmentInBuilder)? updates]) =>
      (EquipmentInBuilder()..update(updates))._build();

  _$EquipmentIn._({required this.name, this.equipmentId}) : super._();
  @override
  EquipmentIn rebuild(void Function(EquipmentInBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EquipmentInBuilder toBuilder() => EquipmentInBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EquipmentIn &&
        name == other.name &&
        equipmentId == other.equipmentId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, equipmentId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EquipmentIn')
          ..add('name', name)
          ..add('equipmentId', equipmentId))
        .toString();
  }
}

class EquipmentInBuilder implements Builder<EquipmentIn, EquipmentInBuilder> {
  _$EquipmentIn? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _equipmentId;
  String? get equipmentId => _$this._equipmentId;
  set equipmentId(String? equipmentId) => _$this._equipmentId = equipmentId;

  EquipmentInBuilder() {
    EquipmentIn._defaults(this);
  }

  EquipmentInBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _equipmentId = $v.equipmentId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EquipmentIn other) {
    _$v = other as _$EquipmentIn;
  }

  @override
  void update(void Function(EquipmentInBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EquipmentIn build() => _build();

  _$EquipmentIn _build() {
    final _$result = _$v ??
        _$EquipmentIn._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'EquipmentIn', 'name'),
          equipmentId: equipmentId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
