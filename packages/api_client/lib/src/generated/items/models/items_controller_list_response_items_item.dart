class ItemsControllerListResponseItemsItem {
  const ItemsControllerListResponseItemsItem({this.additionalProperties = const {}});

  factory ItemsControllerListResponseItemsItem.fromJson(Map<String, Object?> json) =>
      ItemsControllerListResponseItemsItem(
        additionalProperties: {for (final entry in json.entries) entry.key: entry.value},
      );

  final Map<String, Object?> additionalProperties;

  Map<String, Object?> toJson() => {
    for (final entry in additionalProperties.entries) entry.key: entry.value,
  };
}
