import 'worker_update_request_pay_type.dart';
import 'worker_update_request_status.dart';

class WorkerUpdateRequest {
  const WorkerUpdateRequest({
    this.fullName,
    this.phone,
    this.jobTitle,
    this.hireDate,
    this.terminationDate,
    this.status,
    this.payType,
    this.payCurrency,
    this.notes,
  });

  factory WorkerUpdateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return WorkerUpdateRequest(
      fullName: json.containsKey("fullName") ? json["fullName"] as String : null,
      phone: json.containsKey("phone") ? json["phone"] as String? : null,
      jobTitle: json.containsKey("jobTitle") ? json["jobTitle"] as String? : null,
      hireDate: json.containsKey("hireDate") ? json["hireDate"] as String? : null,
      terminationDate: json.containsKey("terminationDate")
          ? json["terminationDate"] as String?
          : null,
      status: json.containsKey("status")
          ? WorkerUpdateRequestStatus.fromJson(json["status"])
          : null,
      payType: json.containsKey("payType")
          ? WorkerUpdateRequestPayType.fromJson(json["payType"])
          : null,
      payCurrency: json.containsKey("payCurrency") ? json["payCurrency"] as String : null,
      notes: json.containsKey("notes") ? json["notes"] as String? : null,
    );
  }

  final String? fullName;

  final String? phone;

  final String? jobTitle;

  final String? hireDate;

  final String? terminationDate;

  final WorkerUpdateRequestStatus? status;

  final WorkerUpdateRequestPayType? payType;

  final String? payCurrency;

  final String? notes;

  static const _knownKeys = <String>{
    "fullName",
    "phone",
    "jobTitle",
    "hireDate",
    "terminationDate",
    "status",
    "payType",
    "payCurrency",
    "notes",
  };

  Map<String, Object?> toJson() => {
    if (this.fullName != null) "fullName": this.fullName,
    if (this.phone != null) "phone": this.phone,
    if (this.jobTitle != null) "jobTitle": this.jobTitle,
    if (this.hireDate != null) "hireDate": this.hireDate,
    if (this.terminationDate != null) "terminationDate": this.terminationDate,
    if (this.status != null) "status": this.status?.toJson(),
    if (this.payType != null) "payType": this.payType?.toJson(),
    if (this.payCurrency != null) "payCurrency": this.payCurrency,
    if (this.notes != null) "notes": this.notes,
  };
}
