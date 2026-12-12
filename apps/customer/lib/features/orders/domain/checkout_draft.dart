import 'package:bkdash_core/bkdash_core.dart';

import 'customer_order.dart';

/// The field a checkout validation can complain about.
enum CheckoutField { address, contactName, contactPhone, requestedDate, note }

/// The request the review step sends, and the only fields it may send.
///
/// design/02 whitelists the body: `currency`, `deliveryMethod`, the delivery
/// fields, `requestedDeliveryDate`, `customerNote` and the lines. Prices,
/// discounts, fees, tax, the fx rate, the order date and internal notes are the
/// server's to decide and are never built here.
final class CheckoutDraft {
  const CheckoutDraft({
    required this.currency,
    required this.method,
    required this.lines,
    this.address,
    this.contactName,
    this.contactPhone,
    this.requestedDate,
    this.note,
  });

  final String currency;
  final FulfilmentMethod method;

  /// `itemId` → quantity; every line of one currency.
  final List<({String itemId, String quantity})> lines;

  final String? address;
  final String? contactName;
  final String? contactPhone;

  /// The day the customer asks for, in the factory's calendar.
  final BusinessDate? requestedDate;
  final String? note;

  bool get isDelivery => method == FulfilmentMethod.delivery;

  /// The whitelisted JSON body `POST /me/orders` accepts.
  ///
  /// The delivery fields are sent only for a delivery order, and an empty note
  /// is omitted rather than sent as `""`.
  Map<String, Object?> toRequestBody() {
    final String trimmedNote = note?.trim() ?? '';
    return <String, Object?>{
      'currency': currency,
      'deliveryMethod': isDelivery ? 'DELIVERY' : 'PICKUP',
      if (isDelivery) ...<String, Object?>{
        'deliveryAddress': address?.trim(),
        'deliveryContactName': contactName?.trim(),
        'deliveryContactPhone': contactPhone?.trim(),
      },
      if (requestedDate != null) 'requestedDeliveryDate': requestedDate!.iso8601,
      if (trimmedNote.isNotEmpty) 'customerNote': trimmedNote,
      'lines': <Map<String, Object?>>[
        for (final line in lines)
          <String, Object?>{'itemId': line.itemId, 'quantity': line.quantity},
      ],
    };
  }
}

/// The checkout form's problems, one per field.
final class CheckoutValidation {
  const CheckoutValidation(this.errors);

  final Map<CheckoutField, String?> errors;

  String? operator [](CheckoutField field) => errors[field];

  bool get isValid => errors.values.every((error) => error == null);

  bool get isEmpty => errors.values.every((error) => error == null);
}

/// Why a value the form needs is missing or wrong.
enum CheckoutProblem { required, tooLong, invalidPhone, dateInPast }
