import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';

class CreditBookItem extends Equatable {
  const CreditBookItem({
    required this.partyId,
    required this.partyName,
    required this.partyType,
    required this.amount,
    this.phone,
    this.village,
  });

  final String partyId;
  final String partyName;
  /// `customer` or `supplier`.
  final String partyType;
  final double amount;
  final String? phone;
  final String? village;

  CreditBookItem copyWith({
    String? partyId,
    String? partyName,
    String? partyType,
    double? amount,
    String? phone,
    String? village,
  }) {
    return CreditBookItem(
      partyId: partyId ?? this.partyId,
      partyName: partyName ?? this.partyName,
      partyType: partyType ?? this.partyType,
      amount: amount ?? this.amount,
      phone: phone ?? this.phone,
      village: village ?? this.village,
    );
  }

  factory CreditBookItem.fromJson(Map<String, dynamic> json) {
    return CreditBookItem(
      partyId: json['party_id'] as String? ??
          json['id'] as String? ??
          '',
      partyName: json['party_name'] as String? ??
          json['name'] as String? ??
          '',
      partyType: json['party_type'] as String? ?? 'customer',
      amount: NumberUtils.readDouble(
        json['amount'] ?? json['due_amount'] ?? json['payable_amount'],
      ),
      phone: json['phone'] as String?,
      village: json['village'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'party_id': partyId,
        'party_name': partyName,
        'party_type': partyType,
        'amount': NumberUtils.roundMoney(amount),
        'phone': phone,
        'village': village,
      };

  @override
  List<Object?> get props =>
      [partyId, partyName, partyType, amount, phone, village];
}
