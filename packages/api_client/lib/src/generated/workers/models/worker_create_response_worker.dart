import 'worker_create_response_worker_pay_type.dart';
import 'worker_create_response_worker_status.dart';

class WorkerCreateResponseWorker {
  const WorkerCreateResponseWorker({
    required this.workerId,
    required this.code,
    required this.fullName,
    required this.phone,
    required this.jobTitle,
    required this.hireDate,
    required this.terminationDate,
    required this.status,
    required this.payType,
    required this.payCurrency,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WorkerCreateResponseWorker.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    if (!json.containsKey("phone")) {
      throw ArgumentError("Missing required property: phone");
    }
    if (!json.containsKey("jobTitle")) {
      throw ArgumentError("Missing required property: jobTitle");
    }
    if (!json.containsKey("hireDate")) {
      throw ArgumentError("Missing required property: hireDate");
    }
    if (!json.containsKey("terminationDate")) {
      throw ArgumentError("Missing required property: terminationDate");
    }
    if (!json.containsKey("notes")) {
      throw ArgumentError("Missing required property: notes");
    }
    return WorkerCreateResponseWorker(
      workerId: json["workerId"] as String,
      code: json["code"] as String,
      fullName: json["fullName"] as String,
      phone: json["phone"] as String?,
      jobTitle: json["jobTitle"] as String?,
      hireDate: json["hireDate"] as String?,
      terminationDate: json["terminationDate"] as String?,
      status: WorkerCreateResponseWorkerStatus.fromJson(json["status"]),
      payType: WorkerCreateResponseWorkerPayType.fromJson(json["payType"]),
      payCurrency: json["payCurrency"] as String,
      notes: json["notes"] as String?,
      createdAt: DateTime.parse(json["createdAt"] as String).toUtc(),
      updatedAt: DateTime.parse(json["updatedAt"] as String).toUtc(),
    );
  }

  final String workerId;

  final String code;

  final String fullName;

  final String? phone;

  final String? jobTitle;

  final String? hireDate;

  final String? terminationDate;

  final WorkerCreateResponseWorkerStatus status;

  final WorkerCreateResponseWorkerPayType payType;

  final String payCurrency;

  final String? notes;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const _knownKeys = <String>{
    "workerId",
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
    "createdAt",
    "updatedAt",
  };

  Map<String, Object?> toJson() => {
    "workerId": this.workerId,
    "code": this.code,
    "fullName": this.fullName,
    "phone": this.phone,
    "jobTitle": this.jobTitle,
    "hireDate": this.hireDate,
    "terminationDate": this.terminationDate,
    "status": this.status.toJson(),
    "payType": this.payType.toJson(),
    "payCurrency": this.payCurrency,
    "notes": this.notes,
    "createdAt": this.createdAt.toUtc().toIso8601String(),
    "updatedAt": this.updatedAt.toUtc().toIso8601String(),
  };
}
