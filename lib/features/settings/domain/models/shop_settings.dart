import 'package:equatable/equatable.dart';

import '../../../../core/utils/number_utils.dart';

class ShopSettings extends Equatable {
  const ShopSettings({
    this.name,
    this.ownerName,
    this.phone,
    this.openingCash,
    this.openingUpi,
    this.language,
  });

  final String? name;
  final String? ownerName;
  final String? phone;
  final double? openingCash;
  final double? openingUpi;
  final String? language;

  ShopSettings copyWith({
    String? name,
    String? ownerName,
    String? phone,
    double? openingCash,
    double? openingUpi,
    String? language,
  }) {
    return ShopSettings(
      name: name ?? this.name,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      openingCash: openingCash ?? this.openingCash,
      openingUpi: openingUpi ?? this.openingUpi,
      language: language ?? this.language,
    );
  }

  factory ShopSettings.fromJson(Map<String, dynamic> json) {
    return ShopSettings(
      name: json['name'] as String?,
      ownerName: json['owner_name'] as String?,
      phone: json['phone'] as String?,
      openingCash: NumberUtils.readDoubleOrNull(json['opening_cash']),
      openingUpi: NumberUtils.readDoubleOrNull(json['opening_upi']),
      language: json['language'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'owner_name': ownerName,
        'phone': phone,
        'opening_cash': openingCash == null
            ? null
            : NumberUtils.roundMoney(openingCash!),
        'opening_upi':
            openingUpi == null ? null : NumberUtils.roundMoney(openingUpi!),
        'language': language,
      };

  @override
  List<Object?> get props =>
      [name, ownerName, phone, openingCash, openingUpi, language];
}
