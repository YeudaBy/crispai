// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'equipment.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Equipment extends Equipment {
  @override
  final String name;
  @override
  final String? equipmentId;

  factory _$Equipment([void Function(EquipmentBuilder)? updates]) =>
      (EquipmentBuilder()..update(updates))._build();

  _$Equipment._({required this.name, this.equipmentId}) : super._();
  @override
  Equipment rebuild(void Function(EquipmentBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EquipmentBuilder toBuilder() => EquipmentBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Equipment &&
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
    return (newBuiltValueToStringHelper(r'Equipment')
          ..add('name', name)
          ..add('equipmentId', equipmentId))
        .toString();
  }
}

class EquipmentBuilder implements Builder<Equipment, EquipmentBuilder> {
  _$Equipment? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _equipmentId;
  String? get equipmentId => _$this._equipmentId;
  set equipmentId(String? equipmentId) => _$this._equipmentId = equipmentId;

  EquipmentBuilder() {
    Equipment._defaults(this);
  }

  EquipmentBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _equipmentId = $v.equipmentId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Equipment other) {
    _$v = other as _$Equipment;
  }

  @override
  void update(void Function(EquipmentBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Equipment build() => _build();

  _$Equipment _build() {
    final _$result = _$v ??
        _$Equipment._(
          name:
              BuiltValueNullFieldError.checkNotNull(name, r'Equipment', 'name'),
          equipmentId: equipmentId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
