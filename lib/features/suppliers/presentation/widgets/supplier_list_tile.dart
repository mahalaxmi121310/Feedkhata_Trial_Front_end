import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/party_list_tile.dart';
import '../../domain/models/supplier.dart';

class SupplierListTile extends StatelessWidget {
  const SupplierListTile({
    super.key,
    required this.supplier,
    required this.onTap,
  });

  final Supplier supplier;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PartyListTile(
      name: supplier.name,
      village: supplier.village,
      phone: supplier.phone,
      amountLabel: AppStrings.payableAmount,
      amount: supplier.payableAmount,
      onTap: onTap,
    );
  }
}
