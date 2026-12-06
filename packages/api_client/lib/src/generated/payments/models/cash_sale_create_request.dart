import 'cash_sale_create_request_lines_item.dart';
import 'cash_sale_create_request_method.dart';

class CashSaleCreateRequest {
  const CashSaleCreateRequest({
    this.permissions,
    required this.customerId,
    this.customerName,
    this.customerPhone,
    required this.currency,
    this.fxRate,
    this.invoiceDate,
    this.dueDate,
    this.note,
    required this.lines,
    required this.tenderCurrency,
    required this.tenderAmount,
    this.tenderFxRate,
    this.method = CashSaleCreateRequestMethod.cash,
    this.accountId,
    this.reference,
    this.paymentNote,
  });

  factory CashSaleCreateRequest.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return CashSaleCreateRequest(
      permissions: json.containsKey("permissions")
          ? (json["permissions"] as List<Object?>).map((item) => item as String).toList()
          : null,
      customerId: json["customerId"] as String,
      customerName: json.containsKey("customerName") ? json["customerName"] as String : null,
      customerPhone: json.containsKey("customerPhone") ? json["customerPhone"] as String : null,
      currency: json["currency"] as String,
      fxRate: json.containsKey("fxRate") ? json["fxRate"] as String : null,
      invoiceDate: json.containsKey("invoiceDate") ? json["invoiceDate"] as String : null,
      dueDate: json.containsKey("dueDate") ? json["dueDate"] as String : null,
      note: json.containsKey("note") ? json["note"] as String : null,
      lines: (json["lines"] as List<Object?>)
          .map((item) => CashSaleCreateRequestLinesItem.fromJson(item as Map<String, Object?>))
          .toList(),
      tenderCurrency: json["tenderCurrency"] as String,
      tenderAmount: json["tenderAmount"] as String,
      tenderFxRate: json.containsKey("tenderFxRate") ? json["tenderFxRate"] as String : null,
      method: json.containsKey("method")
          ? CashSaleCreateRequestMethod.fromJson(json["method"])
          : CashSaleCreateRequestMethod.cash,
      accountId: json.containsKey("accountId") ? json["accountId"] as String : null,
      reference: json.containsKey("reference") ? json["reference"] as String : null,
      paymentNote: json.containsKey("paymentNote") ? json["paymentNote"] as String : null,
    );
  }

  final List<String>? permissions;

  final String customerId;

  final String? customerName;

  final String? customerPhone;

  final String currency;

  final String? fxRate;

  final String? invoiceDate;

  final String? dueDate;

  final String? note;

  final List<CashSaleCreateRequestLinesItem> lines;

  final String tenderCurrency;

  final String tenderAmount;

  final String? tenderFxRate;

  final CashSaleCreateRequestMethod method;

  final String? accountId;

  final String? reference;

  final String? paymentNote;

  static const _knownKeys = <String>{
    "permissions",
    "customerId",
    "customerName",
    "customerPhone",
    "currency",
    "fxRate",
    "invoiceDate",
    "dueDate",
    "note",
    "lines",
    "tenderCurrency",
    "tenderAmount",
    "tenderFxRate",
    "method",
    "accountId",
    "reference",
    "paymentNote",
  };

  Map<String, Object?> toJson() => {
    if (this.permissions != null) "permissions": this.permissions?.map((item) => item).toList(),
    "customerId": this.customerId,
    if (this.customerName != null) "customerName": this.customerName,
    if (this.customerPhone != null) "customerPhone": this.customerPhone,
    "currency": this.currency,
    if (this.fxRate != null) "fxRate": this.fxRate,
    if (this.invoiceDate != null) "invoiceDate": this.invoiceDate,
    if (this.dueDate != null) "dueDate": this.dueDate,
    if (this.note != null) "note": this.note,
    "lines": this.lines.map((item) => item.toJson()).toList(),
    "tenderCurrency": this.tenderCurrency,
    "tenderAmount": this.tenderAmount,
    if (this.tenderFxRate != null) "tenderFxRate": this.tenderFxRate,
    "method": this.method.toJson(),
    if (this.accountId != null) "accountId": this.accountId,
    if (this.reference != null) "reference": this.reference,
    if (this.paymentNote != null) "paymentNote": this.paymentNote,
  };
}
