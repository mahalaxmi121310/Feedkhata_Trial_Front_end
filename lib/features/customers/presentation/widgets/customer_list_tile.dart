import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/party_list_tile.dart';
import '../../domain/models/customer.dart';

class CustomerListTile extends StatelessWidget {
  const CustomerListTile({
    super.key,
    required this.customer,
    required this.onTap,
  });

  final Customer customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PartyListTile(
      name: customer.name,
      village: customer.village,
      phone: customer.phone,
      amountLabel: AppStrings.statusDue,
      amount: customer.dueAmount,
      onTap: onTap,
    );
  }
}
