enum ProductUnit {
  bag,
  kg;

  String toJson() => name;

  static ProductUnit fromJson(String value) {
    return ProductUnit.values.firstWhere(
      (e) => e.name == value,
      orElse: () => throw FormatException('Unknown ProductUnit: $value'),
    );
  }
}
