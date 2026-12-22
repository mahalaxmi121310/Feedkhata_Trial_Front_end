import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/party_ledger_view.dart';
import '../customer_providers.dart';

class CustomerLedgerTab extends ConsumerWidget {
  const CustomerLedgerTab({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PartyLedgerView(
      value: ref.watch(customerLedgerProvider(customerId)),
      onRetry: () {
        ref.invalidate(customerDetailProvider(customerId));
        ref.invalidate(customerLedgerProvider(customerId));
      },
      onRefresh: () async {
        ref.invalidate(customerDetailProvider(customerId));
        ref.invalidate(customerLedgerProvider(customerId));
        await Future.wait([
          ref.read(customerDetailProvider(customerId).future),
          ref.read(customerLedgerProvider(customerId).future),
        ]);
      },
    );
  }
}
