import 'package:bkdash_testing/bkdash_testing.dart';

/// The user and customer ids every customer test uses; the session's token
/// claims carry the same user id.
const String meTestUserId = '11111111-1111-1111-1111-111111111111';
const String meTestCustomerId = '22222222-2222-2222-2222-222222222222';

/// One `GET /me` body in the contract's shape.
///
/// [status] null is the not-provisioned answer: no customer, PENDING
/// provisioning. A non-null status is an existing customer, READY.
Map<String, Object?> meJson({
  required String? status,
  String userId = meTestUserId,
  String customerId = meTestCustomerId,
  String? provisioning,
  String name = 'Contract Customer',
  String? contactName,
  String? phone,
  String? email,
  String? address,
  String? city,
}) {
  return <String, Object?>{
    'user': <String, Object?>{'userId': userId, 'role': 'CUSTOMER', 'permissions': <String>[]},
    'customer': status == null
        ? null
        : <String, Object?>{
            'customerId': customerId,
            'code': 'C-0001',
            'type': 'WHOLESALE',
            'status': status,
            'name': name,
            'contactName': contactName,
            'phone': phone,
            'email': email,
            'address': address,
            'city': city,
            'userId': userId,
            'priceListId': null,
            'creditLimitBase': null,
            'paymentTermsDays': null,
            'taxNumber': null,
            'mergedIntoId': null,
            'notes': null,
          },
    'provisioning': provisioning ?? (status == null ? 'PENDING' : 'READY'),
  };
}

/// A stateful `/v1/me` endpoint: the test sets [status] between calls.
///
/// [statuses], when non-empty, is consumed one value per call before [status]
/// is used again, which is how the poll test changes the answer mid-flight
/// without racing the timer. Every other path answers 404, so a test fails
/// loudly if a screen calls a route it did not set up.
final class FakeMeBackend {
  FakeMeBackend({this.status, this.meStatus = 200, List<String?> statuses = const <String?>[]})
    : _statuses = <String?>[...statuses];

  /// null = not provisioned; otherwise the customer's wire status.
  String? status;
  int meStatus;

  /// The user id the response carries; the session must match it.
  String userId = meTestUserId;
  String customerId = meTestCustomerId;

  /// The read-only profile fields the `/me` answer carries.
  String name = 'Contract Customer';
  String? contactName;
  String? phone;
  String? email;
  String? address;
  String? city;

  int calls = 0;

  /// How many times the orders route was read, including the C4.3 check.
  int ordersCalls = 0;

  /// The orders the list and the C4.3 badge check read.
  List<Object?> orders = <Object?>[];

  final List<String?> _statuses;

  DioResponder get responder => (request) async {
    // C3: the shell's orders branch reads its list as soon as it opens.
    if (request.path == '/v1/me/orders' && request.method == 'GET') {
      ordersCalls++;
      return jsonResponse(<String, Object?>{
        'orders': orders,
        'total': orders.length,
        'limit': 20,
        'offset': 0,
      });
    }
    // C4.1: the statement branch reads one currency and window on open.
    if (request.path == '/v1/me/statement' && request.method == 'GET') {
      return jsonResponse(<String, Object?>{
        'customerId': customerId,
        'customerName': 'Contract Customer',
        'currency': request.queryParameters['currency'] ?? 'SYP',
        'openingBalance': '0.00',
        'entries': <Object?>[],
        'closingBalance': '0.00',
        'format': 'JSON',
        'csv': null,
      });
    }
    if (request.path != '/v1/me') {
      return jsonResponse(<String, Object?>{'code': 'not_found'}, statusCode: 404);
    }
    calls++;
    if (_statuses.isNotEmpty) status = _statuses.removeAt(0);
    if (meStatus != 200) {
      return jsonResponse(<String, Object?>{
        'code': 'internal_error',
        'message': 'the server failed',
      }, statusCode: meStatus);
    }
    return jsonResponse(
      meJson(
        status: status,
        userId: userId,
        customerId: customerId,
        name: name,
        contactName: contactName,
        phone: phone,
        email: email,
        address: address,
        city: city,
      ),
    );
  };
}
