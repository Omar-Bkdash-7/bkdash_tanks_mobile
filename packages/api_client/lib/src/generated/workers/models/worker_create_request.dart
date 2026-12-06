import 'worker_create_request_pay_type.dart';
import 'worker_create_request_status.dart';

class WorkerCreateRequest {
  const WorkerCreateRequest({
    required this.code,
    required this.fullName,
    this.phone,
    this.jobTitle,
    this.hireDate,
    this.terminationDate,
    this.status,
    required this.payType,
    required this.payCurrency,
    this.notes,
  });

  factory WorkerCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return WorkerCreateRequest(
      code: json["code"] as String,
      fullName: json["fullName"] as String,
      phone: json.containsKey("phone") ? json["phone"] as String : null,
      jobTitle: json.containsKey("jobTitle") ? json["jobTitle"] as String : null,
      hireDate: json.containsKey("hireDate") ? json["hireDate"] as String : null,
      terminationDate: json.containsKey("terminationDate")
          ? json["terminationDate"] as String
          : null,
      status: json.containsKey("status")
          ? WorkerCreateRequestStatus.fromJson(json["status"])
          : null,
      payType: WorkerCreateRequestPayType.fromJson(json["payType"]),
      payCurrency: json["payCurrency"] as String,
      notes: json.containsKey("notes") ? json["notes"] as String : null,
    );
  }

  final String code;

  final String fullName;

  final String? phone;

  final String? jobTitle;

  final String? hireDate;

  final String? terminationDate;

  final WorkerCreateRequestStatus? status;

  final WorkerCreateRequestPayType payType;

  final String payCurrency;

  final String? notes;

  static const _knownKeys = <String>{
    "code",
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
    "code": this.code,
    "fullName": this.fullName,
    if (this.phone != null) "phone": this.phone,
    if (this.jobTitle != null) "jobTitle": this.jobTitle,
    if (this.hireDate != null) "hireDate": this.hireDate,
    if (this.terminationDate != null) "terminationDate": this.terminationDate,
    if (this.status != null) "status": this.status?.toJson(),
    "payType": this.payType.toJson(),
    "payCurrency": this.payCurrency,
    if (this.notes != null) "notes": this.notes,
  };
}
