/// Recorded payment mode (no real payment processing).
enum PaymentMode {
  cash,
  upi,
  credit;

  String toJson() => name;

  static PaymentMode fromJson(String value) {
    return PaymentMode.values.firstWhere(
      (e) => e.name == value,
      orElse: () => throw FormatException('Unknown PaymentMode: $value'),
    );
  }
}
