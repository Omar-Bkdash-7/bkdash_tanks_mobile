/// The equipment of S6.1: kilns, machines, generators, molds and vehicles.
library;

/// The kinds of equipment the contract names.
enum EquipmentType {
  machine('MACHINE'),
  generator('GENERATOR'),
  mold('MOLD'),
  vehicle('VEHICLE'),
  other('OTHER');

  const EquipmentType(this.wireName);

  final String wireName;

  static EquipmentType? tryParse(Object? value) {
    for (final type in EquipmentType.values) {
      if (type.wireName == value) return type;
    }
    return null;
  }

  static EquipmentType parse(Object? value) {
    final EquipmentType? type = tryParse(value);
    if (type == null) throw FormatException('unknown equipment type: $value');
    return type;
  }
}

/// Whether the equipment can take a run.
enum EquipmentStatus {
  active('ACTIVE'),
  maintenance('MAINTENANCE'),
  retired('RETIRED');

  const EquipmentStatus(this.wireName);

  final String wireName;

  static EquipmentStatus? tryParse(Object? value) {
    for (final status in EquipmentStatus.values) {
      if (status.wireName == value) return status;
    }
    return null;
  }

  static EquipmentStatus parse(Object? value) {
    final EquipmentStatus? status = tryParse(value);
    if (status == null) throw FormatException('unknown equipment status: $value');
    return status;
  }
}

/// One piece of equipment: the list row and the detail snapshot are the same
/// shape.
final class Equipment {
  const Equipment({
    required this.equipmentId,
    required this.code,
    required this.name,
    required this.type,
    required this.status,
    required this.notes,
    required this.defaultFuelItemId,
  });

  factory Equipment.fromJson(Map<String, Object?> json) {
    return Equipment(
      equipmentId: _string(json, 'equipmentId'),
      code: _string(json, 'code'),
      name: _string(json, 'name'),
      type: EquipmentType.parse(json['type']),
      status: EquipmentStatus.parse(json['status']),
      defaultFuelItemId: _optionalString(json['defaultFuelItemId'], 'defaultFuelItemId'),
      notes: _optionalString(json['notes'], 'notes'),
    );
  }

  final String equipmentId;
  final String code;
  final String name;
  final EquipmentType type;
  final EquipmentStatus status;

  /// The fuel item a fuel record starts from, when the account set one.
  final String? defaultFuelItemId;

  /// The contract sends the key even when null; a missing key is a break.
  final String? notes;

  bool get isRetired => status == EquipmentStatus.retired;
}

/// One page of equipment with the total the server counted.
final class EquipmentPage {
  const EquipmentPage({
    required this.equipment,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory EquipmentPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['equipment'];
    if (rows is! List<Object?>) {
      throw const FormatException('equipment must be a list');
    }
    return EquipmentPage(
      equipment: <Equipment>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            Equipment.fromJson(row)
          else
            throw const FormatException('an equipment row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<Equipment> equipment;
  final int total;
  final int limit;
  final int offset;
}

/// The master data a create or an edit sends.
///
/// The create route omits an absent optional field; the update route treats a
/// present `null` as "clear", so [toJson] takes the difference.
final class EquipmentWrite {
  const EquipmentWrite({
    required this.code,
    required this.name,
    required this.type,
    this.status,
    this.defaultFuelItemId,
    this.notes,
  });

  /// The contract's code shape: 1..20 of letters, digits, dot, dash,
  /// underscore.
  static final RegExp codePattern = RegExp(r'^[A-Za-z0-9._-]{1,20}$');

  final String code;
  final String name;
  final EquipmentType type;

  /// Only the update route sends a status; a create starts `ACTIVE`.
  final EquipmentStatus? status;
  final String? defaultFuelItemId;
  final String? notes;

  Map<String, Object?> toJson({required bool includeNulls}) {
    final String? trimmedNotes = notes?.trim();
    return <String, Object?>{
      'code': code.trim(),
      'name': name.trim(),
      'type': type.wireName,
      if (status != null) 'status': status!.wireName,
      if (includeNulls || defaultFuelItemId != null) 'defaultFuelItemId': defaultFuelItemId,
      if (includeNulls || trimmedNotes != null) 'notes': trimmedNotes,
    };
  }
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('equipment.$key must be a non-empty string, got $value');
}

String? _optionalString(Object? value, String key) {
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('equipment.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('equipment.$key must be an integer, got $value');
}
