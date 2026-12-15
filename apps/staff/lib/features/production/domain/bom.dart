/// The BOM recipes of S6.2: one finished item and its components.
library;

/// The life of a recipe. Only one recipe per finished item is active.
enum BomStatus {
  draft('DRAFT'),
  active('ACTIVE'),
  archived('ARCHIVED');

  const BomStatus(this.wireName);

  final String wireName;

  static BomStatus? tryParse(Object? value) {
    for (final status in BomStatus.values) {
      if (status.wireName == value) return status;
    }
    return null;
  }

  static BomStatus parse(Object? value) {
    final BomStatus? status = tryParse(value);
    if (status == null) throw FormatException('unknown BOM status: $value');
    return status;
  }
}

/// One component as the server priced it.
final class BomLine {
  const BomLine({
    required this.lineId,
    required this.materialItemId,
    required this.materialSku,
    required this.materialName,
    required this.unitCode,
    required this.quantityPerUnit,
    required this.wastePercent,
  });

  factory BomLine.fromJson(Map<String, Object?> json) {
    return BomLine(
      lineId: _string(json, 'lineId'),
      materialItemId: _string(json, 'materialItemId'),
      materialSku: _string(json, 'materialSku'),
      materialName: _string(json, 'materialName'),
      unitCode: _string(json, 'unitCode'),
      quantityPerUnit: _string(json, 'quantityPerUnit'),
      wastePercent: _string(json, 'wastePercent'),
    );
  }

  final String lineId;
  final String materialItemId;
  final String materialSku;
  final String materialName;
  final String unitCode;
  final String quantityPerUnit;

  /// A percentage below 100; `0` means no expected waste.
  final String wastePercent;
}

/// One recipe: the list row and the detail snapshot are the same shape.
final class Bom {
  const Bom({
    required this.bomId,
    required this.itemId,
    required this.itemSku,
    required this.itemName,
    required this.version,
    required this.status,
    required this.name,
    required this.notes,
    required this.activatedAt,
    required this.activatedBy,
    required this.lines,
  });

  factory Bom.fromJson(Map<String, Object?> json) {
    final Object? rows = json['lines'];
    if (rows is! List<Object?>) {
      throw const FormatException('BOM.lines must be a list');
    }
    return Bom(
      bomId: _string(json, 'bomId'),
      itemId: _string(json, 'itemId'),
      itemSku: _string(json, 'itemSku'),
      itemName: _string(json, 'itemName'),
      version: _int(json, 'version'),
      status: BomStatus.parse(json['status']),
      name: _optionalString(json, 'name'),
      notes: _optionalString(json, 'notes'),
      activatedAt: _optionalString(json, 'activatedAt'),
      activatedBy: _optionalString(json, 'activatedBy'),
      lines: <BomLine>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            BomLine.fromJson(row)
          else
            throw const FormatException('a BOM line must be an object'),
      ],
    );
  }

  final String bomId;
  final String itemId;
  final String itemSku;
  final String itemName;
  final int version;
  final BomStatus status;
  final String? name;
  final String? notes;
  final String? activatedAt;
  final String? activatedBy;
  final List<BomLine> lines;

  bool get isDraft => status == BomStatus.draft;
  bool get isActive => status == BomStatus.active;
}

/// One page of recipes.
final class BomPage {
  const BomPage({
    required this.boms,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory BomPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['boms'];
    if (rows is! List<Object?>) {
      throw const FormatException('boms must be a list');
    }
    return BomPage(
      boms: <Bom>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            Bom.fromJson(row)
          else
            throw const FormatException('a BOM row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<Bom> boms;
  final int total;
  final int limit;
  final int offset;
}

/// One component of a create or an update.
final class BomLineInput {
  const BomLineInput({
    required this.materialItemId,
    required this.quantityPerUnit,
    this.wastePercent,
  });

  /// The contract's quantity shape: a positive decimal, at most 6 fraction
  /// digits.
  static final RegExp quantityPattern = RegExp(r'^\d{1,12}(\.\d{1,6})?$');

  /// The contract's waste shape: below 100, at most 2 fraction digits.
  static final RegExp wastePattern = RegExp(r'^\d{1,3}(\.\d{1,2})?$');

  final String materialItemId;
  final String quantityPerUnit;
  final String? wastePercent;

  Map<String, Object?> toJson() {
    final String? waste = wastePercent?.trim();
    return <String, Object?>{
      'materialItemId': materialItemId,
      'quantityPerUnit': quantityPerUnit.trim(),
      if (waste != null && waste.isNotEmpty) 'wastePercent': waste,
    };
  }
}

/// The create and the update bodies of a recipe.
///
/// A create names its finished item and starts `DRAFT`; the update route omits
/// the item (it cannot change) and treats a present `null` as "clear".
final class BomWrite {
  const BomWrite({this.itemId, this.name, this.notes, required this.lines});

  final String? itemId;
  final String? name;
  final String? notes;
  final List<BomLineInput> lines;

  Map<String, Object?> toCreateJson() {
    final String? trimmedName = name?.trim();
    final String? trimmedNotes = notes?.trim();
    return <String, Object?>{
      'itemId': itemId,
      if (trimmedName != null && trimmedName.isNotEmpty) 'name': trimmedName,
      if (trimmedNotes != null && trimmedNotes.isNotEmpty) 'notes': trimmedNotes,
      'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
    };
  }

  Map<String, Object?> toUpdateJson() {
    final String? trimmedName = name?.trim();
    final String? trimmedNotes = notes?.trim();
    return <String, Object?>{
      'name': trimmedName == null || trimmedName.isEmpty ? null : trimmedName,
      'notes': trimmedNotes == null || trimmedNotes.isEmpty ? null : trimmedNotes,
      'lines': <Map<String, Object?>>[for (final line in lines) line.toJson()],
    };
  }
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('BOM.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('BOM.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('BOM.$key must be an integer, got $value');
}
