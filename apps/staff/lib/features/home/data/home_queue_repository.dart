import 'package:dio/dio.dart';

/// The three counts of the home action queue.
///
/// Each one asks its list endpoint for a single row and reads the `total` the
/// contract returns beside the page, so a count of ten thousand orders costs
/// one row of bandwidth. The filters are the ones design 02 names:
/// `REQUESTED` orders, `PENDING_APPROVAL` customers and `DRAFT` invoices.
final class HomeQueueRepository {
  HomeQueueRepository(this._dio);

  final Dio _dio;

  Future<int> pendingOrders() => _total('/v1/orders', <String, Object?>{'status': 'REQUESTED'});

  Future<int> pendingCustomers() =>
      _total('/v1/customers', <String, Object?>{'status': 'PENDING_APPROVAL'});

  Future<int> draftInvoices() => _total('/v1/invoices', <String, Object?>{'status': 'DRAFT'});

  Future<int> _total(String path, Map<String, Object?> query) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      path,
      queryParameters: <String, Object?>{...query, 'limit': 1},
    );
    final Object? data = response.data;
    if (data is! Map<String, Object?>) {
      throw FormatException('GET $path must answer a JSON object');
    }
    final Object? total = data['total'];
    if (total is! int) {
      throw FormatException('GET $path carried no integer total');
    }
    return total;
  }
}
