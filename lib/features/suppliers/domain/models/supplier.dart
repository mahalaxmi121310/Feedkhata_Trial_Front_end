import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';

class Supplier extends Equatable {
  const Supplier({
    required this.id,
    required this.name,
    this.phone,
    this.village,
    this.address,
    this.notes,
    this.payableAmount = 0,
  });

  final String id;
  final String name;
  final String? phone;
  final String? village;
  final String? address;
  final String? notes;
  final double payableAmount;

  Supplier copyWith({
    String? id,
    String? name,
    String? phone,
    String? village,
    String? address,
    String? notes,
    double? payableAmount,
  }) {
    return Supplier(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      village: village ?? this.village,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      payableAmount: payableAmount ?? this.payableAmount,
    );
  }

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      village: json['village'] as String?,
      address: json['address'] as String?,
      notes: json['notes'] as String?,
      payableAmount:
          NumberUtils.readDouble(json['payable_amount']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'village': village,
        'address': address,
        'notes': notes,
        'payable_amount': NumberUtils.roundMoney(payableAmount),
      };

  Map<String, dynamic> toInputJson() => {
        'name': name,
        'phone': phone,
        'village': village,
        'address': address,
        'notes': notes,
      };

  @override
  List<Object?> get props =>
      [id, name, phone, village, address, notes, payableAmount];
}
