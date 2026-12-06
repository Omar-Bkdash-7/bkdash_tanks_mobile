class FinanceCashFlowReportCurrenciesItem {
  const FinanceCashFlowReportCurrenciesItem({
    required this.currency,
    required this.inflow,
    required this.outflow,
    required this.net,
  });

  factory FinanceCashFlowReportCurrenciesItem.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceCashFlowReportCurrenciesItem(
      currency: json["currency"] as String,
      inflow: json["inflow"] as String,
      outflow: json["outflow"] as String,
      net: json["net"] as String,
    );
  }

  final String currency;

  final String inflow;

  final String outflow;

  final String net;

  static const _knownKeys = <String>{"currency", "inflow", "outflow", "net"};

  Map<String, Object?> toJson() => {
    "currency": this.currency,
    "inflow": this.inflow,
    "outflow": this.outflow,
    "net": this.net,
  };
}
