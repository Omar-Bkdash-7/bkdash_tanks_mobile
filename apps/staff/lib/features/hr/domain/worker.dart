import 'package:bkdash_core/bkdash_core.dart';

/// How a worker is engaged (S7.1).
enum WorkerStatus {
  active('ACTIVE'),
  inactive('INACTIVE'),
  terminated('TERMINATED');

  const WorkerStatus(this.wireName);

  final String wireName;

  static WorkerStatus parse(Object? value) {
    for (final status in WorkerStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown worker status: $value');
  }
}

/// A day rate or a monthly salary (S7.1).
enum PayType {
  daily('DAILY'),
  monthly('MONTHLY');

  const PayType(this.wireName);

  final String wireName;

  static PayType parse(Object? value) {
    for (final type in PayType.values) {
      if (type.wireName == value) return type;
    }
    throw FormatException('unknown pay type: $value');
  }
}

/// One worker as `GET /v1/workers` and its detail route send it.
///
/// The contract sends every nullable field as a present key, so a missing key
/// is a contract break and fails loudly instead of reading as "no phone".
final class Worker {
  const Worker({
    required this.workerId,
    required this.code,
    required this.fullName,
    required this.status,
    required this.payType,
    required this.payCurrency,
    required this.createdAt,
    required this.updatedAt,
    this.phone,
    this.jobTitle,
    this.hireDate,
    this.terminationDate,
    this.notes,
  });

  factory Worker.fromJson(Map<String, Object?> json) {
    return Worker(
      workerId: _string(json, 'workerId'),
      code: _string(json, 'code'),
      fullName: _string(json, 'fullName'),
      phone: _optionalString(json, 'phone'),
      jobTitle: _optionalString(json, 'jobTitle'),
      hireDate: _optionalDate(json, 'hireDate'),
      terminationDate: _optionalDate(json, 'terminationDate'),
      status: WorkerStatus.parse(json['status']),
      payType: PayType.parse(json['payType']),
      payCurrency: _string(json, 'payCurrency'),
      notes: _optionalString(json, 'notes'),
      createdAt: _string(json, 'createdAt'),
      updatedAt: _string(json, 'updatedAt'),
    );
  }

  final String workerId;
  final String code;
  final String fullName;
  final String? phone;
  final String? jobTitle;
  final BusinessDate? hireDate;
  final BusinessDate? terminationDate;
  final WorkerStatus status;
  final PayType payType;
  final String payCurrency;
  final String? notes;
  final String createdAt;
  final String updatedAt;
}

/// One page of workers.
final class WorkerPage {
  const WorkerPage({
    required this.workers,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory WorkerPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['workers'];
    if (rows is! List<Object?>) {
      throw const FormatException('workers must be a list');
    }
    return WorkerPage(
      workers: <Worker>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            Worker.fromJson(row)
          else
            throw const FormatException('a worker row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<Worker> workers;
  final int total;
  final int limit;
  final int offset;
}

/// One effective-dated pay period of a worker.
///
/// A row is never edited: a new period is added and history stays as it was
/// (design 06).
final class WorkerRate {
  const WorkerRate({
    required this.rateId,
    required this.workerId,
    required this.rate,
    required this.currency,
    required this.effectiveFrom,
    required this.createdAt,
    this.effectiveTo,
    this.createdBy,
  });

  factory WorkerRate.fromJson(Map<String, Object?> json) {
    return WorkerRate(
      rateId: _string(json, 'rateId'),
      workerId: _string(json, 'workerId'),
      rate: _string(json, 'rate'),
      currency: _string(json, 'currency'),
      effectiveFrom: _date(json, 'effectiveFrom'),
      effectiveTo: _optionalDate(json, 'effectiveTo'),
      createdBy: _optionalString(json, 'createdBy'),
      createdAt: _string(json, 'createdAt'),
    );
  }

  final String rateId;
  final String workerId;
  final String rate;
  final String currency;
  final BusinessDate effectiveFrom;

  /// Null while the period is still in force.
  final BusinessDate? effectiveTo;
  final String? createdBy;
  final String createdAt;
}

/// The master data a staff member writes on the create and edit forms.
///
/// The create route omits an absent optional field, while the update route
/// treats a present `null` as "clear" and takes no `code` (it is immutable).
final class WorkerWrite {
  const WorkerWrite({
    required this.code,
    required this.fullName,
    required this.payType,
    required this.payCurrency,
    this.phone,
    this.jobTitle,
    this.hireDate,
    this.terminationDate,
    this.status,
    this.notes,
  });

  factory WorkerWrite.of(Worker worker) => WorkerWrite(
    code: worker.code,
    fullName: worker.fullName,
    payType: worker.payType,
    payCurrency: worker.payCurrency,
    phone: worker.phone,
    jobTitle: worker.jobTitle,
    hireDate: worker.hireDate,
    terminationDate: worker.terminationDate,
    status: worker.status,
    notes: worker.notes,
  );

  /// The contract's code shape: 1..20 of letters, digits, dot, dash,
  /// underscore.
  static final RegExp codePattern = RegExp(r'^[A-Za-z0-9._-]{1,20}$');

  /// The contract's wage shape: dec(18,2) with at most two decimals.
  static final RegExp amountPattern = RegExp(r'^\d{1,16}(\.\d{1,2})?$');

  /// ISO 4217 as the contract stores it.
  static final RegExp currencyPattern = RegExp(r'^[A-Z]{3}$');

  final String code;
  final String fullName;
  final String? phone;
  final String? jobTitle;
  final BusinessDate? hireDate;
  final BusinessDate? terminationDate;
  final WorkerStatus? status;
  final PayType payType;
  final String payCurrency;
  final String? notes;

  Map<String, Object?> toJson({required bool includeNulls}) {
    return <String, Object?>{
      if (!includeNulls) 'code': code,
      'fullName': fullName,
      if (includeNulls || phone != null) 'phone': phone,
      if (includeNulls || jobTitle != null) 'jobTitle': jobTitle,
      if (includeNulls || hireDate != null) 'hireDate': hireDate?.iso8601,
      if (includeNulls || terminationDate != null) 'terminationDate': terminationDate?.iso8601,
      'status': ?status?.wireName,
      'payType': payType.wireName,
      'payCurrency': payCurrency,
      if (includeNulls || notes != null) 'notes': notes,
    };
  }
}

/// A new effective-dated pay period of one worker.
final class WorkerRateWrite {
  const WorkerRateWrite({
    required this.rate,
    required this.currency,
    required this.effectiveFrom,
    this.effectiveTo,
  });

  final String rate;
  final String currency;
  final BusinessDate effectiveFrom;
  final BusinessDate? effectiveTo;

  Map<String, Object?> toJson() => <String, Object?>{
    'rate': rate,
    'currency': currency,
    'effectiveFrom': effectiveFrom.iso8601,
    if (effectiveTo != null) 'effectiveTo': effectiveTo!.iso8601,
  };
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('worker.$key must be a non-empty string, got $value');
}

String? _optionalString(Map<String, Object?> map, String key) {
  if (!map.containsKey(key)) {
    throw FormatException('worker.$key must be present, even when null');
  }
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('worker.$key must be a string or null, got $value');
}

BusinessDate _date(Map<String, Object?> map, String key) {
  return BusinessDate.parse(_string(map, key));
}

BusinessDate? _optionalDate(Map<String, Object?> map, String key) {
  final String? raw = _optionalString(map, key);
  return raw == null ? null : BusinessDate.parse(raw);
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('worker.$key must be an integer, got $value');
}
