import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';
import 'package:decimal/decimal.dart';

/// Whether a transfer is still in the books or was voided.
enum TransferStatus {
  confirmed('CONFIRMED'),
  voided('VOIDED');

  const TransferStatus(this.wireName);

  final String wireName;

  static TransferStatus parse(Object? value) {
    for (final status in TransferStatus.values) {
      if (status.wireName == value) return status;
    }
    throw FormatException('unknown transfer status: $value');
  }
}

/// One transfer between two accounts as the contract sends it (S8.3).
///
/// The two currencies come from the accounts; `fxRate` is the base currency's
/// units per one unit of the non-base side (1 for a same-currency transfer).
/// Nullable fields (`note`, `voidedAt`) must still be present as keys.
final class AccountTransfer {
  const AccountTransfer({
    required this.transferId,
    required this.docNo,
    required this.fromAccountId,
    required this.toAccountId,
    required this.fromCurrency,
    required this.toCurrency,
    required this.fromAmount,
    required this.toAmount,
    required this.fxRate,
    required this.transferDate,
    required this.status,
    required this.note,
    required this.voidedAt,
    required this.createdAt,
  });

  factory AccountTransfer.fromJson(Map<String, Object?> json) {
    return AccountTransfer(
      transferId: _string(json, 'transferId'),
      docNo: _string(json, 'docNo'),
      fromAccountId: _string(json, 'fromAccountId'),
      toAccountId: _string(json, 'toAccountId'),
      fromCurrency: _string(json, 'fromCurrency'),
      toCurrency: _string(json, 'toCurrency'),
      fromAmount: _string(json, 'fromAmount'),
      toAmount: _string(json, 'toAmount'),
      fxRate: _string(json, 'fxRate'),
      transferDate: BusinessDate.parse(_string(json, 'transferDate')),
      status: TransferStatus.parse(json['status']),
      note: _nullableString(json, 'note'),
      voidedAt: _nullableString(json, 'voidedAt'),
      createdAt: _string(json, 'createdAt'),
    );
  }

  final String transferId;
  final String docNo;
  final String fromAccountId;
  final String toAccountId;
  final String fromCurrency;
  final String toCurrency;
  final String fromAmount;
  final String toAmount;
  final String fxRate;
  final BusinessDate transferDate;
  final TransferStatus status;
  final String? note;
  final String? voidedAt;
  final String createdAt;

  bool get isCrossCurrency => fromCurrency != toCurrency;

  bool get isVoided => status == TransferStatus.voided;
}

/// One page of transfers.
final class TransferPage {
  const TransferPage({
    required this.transfers,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory TransferPage.fromJson(Map<String, Object?> json) {
    final Object? rows = json['transfers'];
    if (rows is! List<Object?>) {
      throw const FormatException('transfers must be a list');
    }
    return TransferPage(
      transfers: <AccountTransfer>[
        for (final row in rows)
          if (row is Map<String, Object?>)
            AccountTransfer.fromJson(row)
          else
            throw const FormatException('a transfer row must be an object'),
      ],
      total: _int(json, 'total'),
      limit: _int(json, 'limit'),
      offset: _int(json, 'offset'),
    );
  }

  final List<AccountTransfer> transfers;
  final int total;
  final int limit;
  final int offset;
}

/// The `POST /v1/transfers` body (S8.3).
///
/// `fxRate` is optional on the contract: omitted, finance uses the current
/// official rate for the non-base side. A same-currency transfer sends none.
/// `note` is omitted when empty; `transferDate` is the one required date.
final class TransferCreateWrite {
  const TransferCreateWrite({
    required this.fromAccountId,
    required this.toAccountId,
    required this.fromAmount,
    required this.transferDate,
    this.fxRate,
    this.note,
  });

  /// The contract's amount shape: dec(18,2) with at most two decimals.
  static final RegExp amountPattern = RegExp(r'^\d{1,16}(\.\d{1,2})?$');

  /// The contract's rate shape: dec(18,6) with at most six decimals.
  static final RegExp ratePattern = RegExp(r'^\d{1,12}(\.\d{1,6})?$');

  static const int noteMaxLength = 2000;

  final String fromAccountId;
  final String toAccountId;
  final String fromAmount;
  final BusinessDate transferDate;
  final String? fxRate;
  final String? note;

  Map<String, Object?> toJson() {
    final String? trimmedRate = _trimmedOrNull(fxRate);
    final String? trimmedNote = _trimmedOrNull(note);
    return <String, Object?>{
      'fromAccountId': fromAccountId,
      'toAccountId': toAccountId,
      'fromAmount': fromAmount.trim(),
      'fxRate': ?trimmedRate,
      'transferDate': transferDate.iso8601,
      'note': ?trimmedNote,
    };
  }
}

/// A saved transfer plus the server's rate warning for the answer, when it
/// sent one. The warning is informational: the transfer was posted.
final class TransferResult {
  const TransferResult({required this.transfer, this.deviationWarning});

  final AccountTransfer transfer;

  /// The raw `X-Rate-Deviation-Warning` header; the server's own sentence.
  final String? deviationWarning;
}

/// Why a transfer's currencies cannot be converted locally.
enum TransferQuoteError { unsupportedCurrency, missingRate }

/// The server's arithmetic for one transfer, derived before confirming.
final class TransferQuote {
  const TransferQuote({required this.rate, required this.toAmount, required this.impliedRate});

  /// The contract's rate: base units per one unit of the non-base currency.
  final String rate;

  /// The destination amount rounded half-up to the currency's two decimals.
  final String toAmount;

  /// The destination amount divided by the source amount, six decimals.
  final String impliedRate;
}

final class TransferQuoteResult {
  const TransferQuoteResult._({this.quote, this.error});

  const TransferQuoteResult.ok(TransferQuote quote) : this._(quote: quote);

  const TransferQuoteResult.failed(TransferQuoteError error) : this._(error: error);

  final TransferQuote? quote;
  final TransferQuoteError? error;

  bool get isOk => quote != null;
}

/// The conversion and rounding finance applies to a transfer (S8.3).
///
/// Mirrors `TransfersService.plan`: a same-currency transfer is one for one; a
/// cross-currency transfer needs the base currency on one side and a positive
/// rate; from the non-base side the destination is `from × rate`, from the base
/// side it is `from ÷ rate` rounded half-up to two decimals. The implied rate
/// is the ratio of the two posted amounts, rounded half-up to six decimals.
/// A missing or non-positive rate is [TransferQuoteError.missingRate]; a pair
/// with no base side is [TransferQuoteError.unsupportedCurrency]. Invalid
/// amount or rate strings throw [FormatException]; the form validates them.
TransferQuoteResult quoteTransfer({
  required String fromCurrency,
  required String toCurrency,
  required String fromAmount,
  required String baseCurrency,
  String? fxRate,
}) {
  final String from = MoneyScale.canonicalCode(fromCurrency);
  final String to = MoneyScale.canonicalCode(toCurrency);
  final String base = MoneyScale.canonicalCode(baseCurrency);
  final String amountText = fromAmount.trim();
  if (!TransferCreateWrite.amountPattern.hasMatch(amountText)) {
    throw FormatException(
      'transfer.fromAmount must be an amount with at most two decimals',
      fromAmount,
    );
  }
  final Decimal fromValue = Decimal.parse(amountText);
  if (from == to) {
    return TransferQuoteResult.ok(
      TransferQuote(
        rate: '1.000000',
        toAmount: formatDecimal(fromValue.round(scale: 2), 2),
        impliedRate: '1.000000',
      ),
    );
  }

  final String nonBase;
  if (from == base) {
    nonBase = to;
  } else if (to == base) {
    nonBase = from;
  } else {
    return const TransferQuoteResult.failed(TransferQuoteError.unsupportedCurrency);
  }

  final String rawRate = fxRate?.trim() ?? '';
  if (rawRate.isEmpty) {
    return const TransferQuoteResult.failed(TransferQuoteError.missingRate);
  }
  if (!TransferCreateWrite.ratePattern.hasMatch(rawRate)) {
    throw FormatException('transfer.fxRate must be a rate with at most six decimals', rawRate);
  }
  final Decimal rate = Decimal.parse(rawRate);
  if (rate <= Decimal.zero) {
    return const TransferQuoteResult.failed(TransferQuoteError.missingRate);
  }

  final Decimal toValue = from == nonBase
      ? (fromValue * rate).round(scale: 2)
      : (fromValue / rate).toDecimal(scaleOnInfinitePrecision: 34).round(scale: 2);
  final Decimal implied = fromValue == Decimal.zero
      ? Decimal.zero
      : (toValue / fromValue).toDecimal(scaleOnInfinitePrecision: 34).round(scale: 6);

  return TransferQuoteResult.ok(
    TransferQuote(
      rate: formatDecimal(rate, 6),
      toAmount: formatDecimal(toValue, 2),
      impliedRate: formatDecimal(implied, 6),
    ),
  );
}

String? _trimmedOrNull(String? value) {
  if (value == null) return null;
  final String trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String _string(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('transfer.$key must be a non-empty string, got $value');
}

String? _nullableString(Map<String, Object?> map, String key) {
  if (!map.containsKey(key)) {
    throw FormatException('transfer.$key must be present, even when null');
  }
  final Object? value = map[key];
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('transfer.$key must be a string or null, got $value');
}

int _int(Map<String, Object?> map, String key) {
  final Object? value = map[key];
  if (value is int) return value;
  throw FormatException('transfer.$key must be an integer, got $value');
}
