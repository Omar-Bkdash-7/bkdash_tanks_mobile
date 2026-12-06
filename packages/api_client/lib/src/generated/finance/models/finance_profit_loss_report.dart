class FinanceProfitLossReport {
  const FinanceProfitLossReport({
    required this.from,
    required this.to,
    required this.baseCurrency,
    required this.revenue,
    required this.returns,
    required this.costOfGoodsSold,
    required this.grossProfit,
    required this.expenses,
    required this.wages,
    required this.netProfit,
  });

  factory FinanceProfitLossReport.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return FinanceProfitLossReport(
      from: json["from"] as String,
      to: json["to"] as String,
      baseCurrency: json["baseCurrency"] as String,
      revenue: json["revenue"] as String,
      returns: json["returns"] as String,
      costOfGoodsSold: json["costOfGoodsSold"] as String,
      grossProfit: json["grossProfit"] as String,
      expenses: json["expenses"] as String,
      wages: json["wages"] as String,
      netProfit: json["netProfit"] as String,
    );
  }

  final String from;

  final String to;

  final String baseCurrency;

  final String revenue;

  final String returns;

  final String costOfGoodsSold;

  final String grossProfit;

  final String expenses;

  final String wages;

  final String netProfit;

  static const _knownKeys = <String>{
    "from",
    "to",
    "baseCurrency",
    "revenue",
    "returns",
    "costOfGoodsSold",
    "grossProfit",
    "expenses",
    "wages",
    "netProfit",
  };

  Map<String, Object?> toJson() => {
    "from": this.from,
    "to": this.to,
    "baseCurrency": this.baseCurrency,
    "revenue": this.revenue,
    "returns": this.returns,
    "costOfGoodsSold": this.costOfGoodsSold,
    "grossProfit": this.grossProfit,
    "expenses": this.expenses,
    "wages": this.wages,
    "netProfit": this.netProfit,
  };
}
