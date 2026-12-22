import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';

class Customer extends Equatable {
  const Customer({
    required this.id,
    required this.name,
    this.phone,
    this.village,
    this.address,
    this.notes,
    this.dueAmount = 0,
  });

  final String id;
  final String name;
  final String? phone;
  final String? village;
  final String? address;
  final String? notes;
  final double dueAmount;

  Customer copyWith({
    String? id,
    String? name,
    Object? phone = _unset,
    Object? village = _unset,
    Object? address = _unset,
    Object? notes = _unset,
    double? dueAmount,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: identical(phone, _unset) ? this.phone : phone as String?,
      village: identical(village, _unset) ? this.village : village as String?,
      address: identical(address, _unset) ? this.address : address as String?,
      notes: identical(notes, _unset) ? this.notes : notes as String?,
      dueAmount: dueAmount ?? this.dueAmount,
    );
  }

  static const Object _unset = Object();

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      village: json['village'] as String?,
      address: json['address'] as String?,
      notes: json['notes'] as String?,
      dueAmount: NumberUtils.readDouble(json['due_amount']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'village': village,
        'address': address,
        'notes': notes,
        'due_amount': NumberUtils.roundMoney(dueAmount),
      };

  /// Body for create/update (CustomerIn).
  Map<String, dynamic> toInputJson() => {
        'name': name,
        'phone': phone,
        'village': village,
        'address': address,
        'notes': notes,
      };

  @override
  List<Object?> get props =>
      [id, name, phone, village, address, notes, dueAmount];
}
