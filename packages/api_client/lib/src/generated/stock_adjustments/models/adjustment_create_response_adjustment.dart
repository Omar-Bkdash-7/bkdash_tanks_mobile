import 'adjustment_create_response_adjustment_lines_item.dart';
import 'adjustment_create_response_adjustment_status.dart';
import 'adjustment_create_response_adjustment_type.dart';

class AdjustmentCreateResponseAdjustment {
  const AdjustmentCreateResponseAdjustment({
    required this.adjustmentId,
    required this.docNo,
    required this.type,
    required this.status,
    required this.reason,
    required this.businessDate,
    required this.version,
    required this.confirmedAt,
    required this.confirmedBy,
    required this.cancelledAt,
    required this.cancelledBy,
    required this.cancelReason,
    required this.lines,
  });

  factory AdjustmentCreateResponseAdjustment.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("reason")) {
      throw ArgumentError("Missing required property: reason");
    }
    if (!json.containsKey("confirmedAt")) {
      throw ArgumentError("Missing required property: confirmedAt");
    }
    if (!json.containsKey("confirmedBy")) {
      throw ArgumentError("Missing required property: confirmedBy");
    }
    if (!json.containsKey("cancelledAt")) {
      throw ArgumentError("Missing required property: cancelledAt");
    }
    if (!json.containsKey("cancelledBy")) {
      throw ArgumentError("Missing required property: cancelledBy");
    }
    if (!json.containsKey("cancelReason")) {
      throw ArgumentError("Missing required property: cancelReason");
    }
    return AdjustmentCreateResponseAdjustment(
      adjustmentId: json["adjustmentId"] as String,
      docNo: json["docNo"] as String,
      type: AdjustmentCreateResponseAdjustmentType.fromJson(json["type"]),
      status: AdjustmentCreateResponseAdjustmentStatus.fromJson(json["status"]),
      reason: json["reason"] as String?,
      businessDate: json["businessDate"] as String,
      version: _readJsonInteger(json["version"]),
      confirmedAt: json["confirmedAt"] as String?,
      confirmedBy: json["confirmedBy"] as String?,
      cancelledAt: json["cancelledAt"] as String?,
      cancelledBy: json["cancelledBy"] as String?,
      cancelReason: json["cancelReason"] as String?,
      lines: (json["lines"] as List<Object?>)
          .map(
            (item) =>
                AdjustmentCreateResponseAdjustmentLinesItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
    );
  }

  final String adjustmentId;

  final String docNo;

  final AdjustmentCreateResponseAdjustmentType type;

  final AdjustmentCreateResponseAdjustmentStatus status;

  final String? reason;

  final String businessDate;

  final int version;

  final String? confirmedAt;

  final String? confirmedBy;

  final String? cancelledAt;

  final String? cancelledBy;

  final String? cancelReason;

  final List<AdjustmentCreateResponseAdjustmentLinesItem> lines;

  static const _knownKeys = <String>{
    "adjustmentId",
    "docNo",
    "type",
    "status",
    "reason",
    "businessDate",
    "version",
    "confirmedAt",
    "confirmedBy",
    "cancelledAt",
    "cancelledBy",
    "cancelReason",
    "lines",
  };

  Map<String, Object?> toJson() => {
    "adjustmentId": this.adjustmentId,
    "docNo": this.docNo,
    "type": this.type.toJson(),
    "status": this.status.toJson(),
    "reason": this.reason,
    "businessDate": this.businessDate,
    "version": this.version,
    "confirmedAt": this.confirmedAt,
    "confirmedBy": this.confirmedBy,
    "cancelledAt": this.cancelledAt,
    "cancelledBy": this.cancelledBy,
    "cancelReason": this.cancelReason,
    "lines": this.lines.map((item) => item.toJson()).toList(),
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
