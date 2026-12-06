import 'expense_categories_list_response_categories_item.dart';

class ExpenseCategoriesListResponse {
  const ExpenseCategoriesListResponse({
    required this.categories,
    required this.total,
    required this.limit,
    required this.offset,
  });

  factory ExpenseCategoriesListResponse.fromJson(Map<String, Object?> json) {
    if (json.keys.any((key) => !_knownKeys.contains(key))) {
      throw ArgumentError('Unexpected JSON property.');
    }
    return ExpenseCategoriesListResponse(
      categories: (json["categories"] as List<Object?>)
          .map(
            (item) =>
                ExpenseCategoriesListResponseCategoriesItem.fromJson(item as Map<String, Object?>),
          )
          .toList(),
      total: _readJsonInteger(json["total"]),
      limit: _readJsonInteger(json["limit"]),
      offset: _readJsonInteger(json["offset"]),
    );
  }

  final List<ExpenseCategoriesListResponseCategoriesItem> categories;

  final int total;

  final int limit;

  final int offset;

  static const _knownKeys = <String>{"categories", "total", "limit", "offset"};

  Map<String, Object?> toJson() => {
    "categories": this.categories.map((item) => item.toJson()).toList(),
    "total": this.total,
    "limit": this.limit,
    "offset": this.offset,
  };
}

int _readJsonInteger(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is double && value.isFinite && value == value.toInt()) {
    return value.toInt();
  }
  throw FormatException('Expected a JSON integer.', value);
}
