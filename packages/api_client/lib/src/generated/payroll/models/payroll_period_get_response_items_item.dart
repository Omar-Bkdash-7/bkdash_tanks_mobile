import 'payroll_period_get_response_items_item_pay_type.dart';
import 'payroll_period_get_response_items_item_status.dart';

class PayrollPeriodGetResponseItemsItem {
  const PayrollPeriodGetResponseItemsItem({
    required this.itemId,
    required this.periodId,
    required this.workerId,
    required this.payType,
    required this.rate,
    required this.currency,
    required this.fxRate,
    required this.daysWorked,
    required this.grossAmount,
    required this.overtimeAmount,
    required this.bonusAmount,
    required this.deductionAmount,
    required this.advanceRecovered,
    required this.netAmount,
    required this.netBase,
    required this.status,
  });

  factory PayrollPeriodGetResponseItemsItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return PayrollPeriodGetResponseItemsItem(
      itemId: json["itemId"] as String,
      periodId: json["periodId"] as String,
      workerId: json["workerId"] as String,
      payType: PayrollPeriodGetResponseItemsItemPayType.fromJson(json["payType"]),
      rate: json["rate"] as String,
      currency: json["currency"] as String,
      fxRate: json["fxRate"] as String,
      daysWorked: json["daysWorked"] as String,
      grossAmount: json["grossAmount"] as String,
      overtimeAmount: json["overtimeAmount"] as String,
      bonusAmount: json["bonusAmount"] as String,
      deductionAmount: json["deductionAmount"] as String,
      advanceRecovered: json["advanceRecovered"] as String,
      netAmount: json["netAmount"] as String,
      netBase: json["netBase"] as String,
      status: PayrollPeriodGetResponseItemsItemStatus.fromJson(json["status"]),
    );
  }

  final String itemId;

  final String periodId;

  final String workerId;

  final PayrollPeriodGetResponseItemsItemPayType payType;

  final String rate;

  final String currency;

  final String fxRate;

  final String daysWorked;

  final String grossAmount;

  final String overtimeAmount;

  final String bonusAmount;

  final String deductionAmount;

  final String advanceRecovered;

  final String netAmount;

  final String netBase;

  final PayrollPeriodGetResponseItemsItemStatus status;

  static const _knownKeys = <String>{
    "itemId",
    "periodId",
    "workerId",
    "payType",
    "rate",
    "currency",
    "fxRate",
    "daysWorked",
    "grossAmount",
    "overtimeAmount",
    "bonusAmount",
    "deductionAmount",
    "advanceRecovered",
    "netAmount",
    "netBase",
    "status",
  };

  Map<String, Object?> toJson() => {
    "itemId": this.itemId,
    "periodId": this.periodId,
    "workerId": this.workerId,
    "payType": this.payType.toJson(),
    "rate": this.rate,
    "currency": this.currency,
    "fxRate": this.fxRate,
    "daysWorked": this.daysWorked,
    "grossAmount": this.grossAmount,
    "overtimeAmount": this.overtimeAmount,
    "bonusAmount": this.bonusAmount,
    "deductionAmount": this.deductionAmount,
    "advanceRecovered": this.advanceRecovered,
    "netAmount": this.netAmount,
    "netBase": this.netBase,
    "status": this.status.toJson(),
  };
}
