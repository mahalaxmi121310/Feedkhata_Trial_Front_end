import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/party_ledger_view.dart';
import '../supplier_providers.dart';

class SupplierLedgerTab extends ConsumerWidget {
  const SupplierLedgerTab({super.key, required this.supplierId});

  final String supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PartyLedgerView(
      value: ref.watch(supplierLedgerProvider(supplierId)),
      onRetry: () {
        ref.invalidate(supplierDetailProvider(supplierId));
        ref.invalidate(supplierLedgerProvider(supplierId));
      },
      onRefresh: () async {
        ref.invalidate(supplierDetailProvider(supplierId));
        ref.invalidate(supplierLedgerProvider(supplierId));
        await Future.wait([
          ref.read(supplierDetailProvider(supplierId).future),
          ref.read(supplierLedgerProvider(supplierId).future),
        ]);
      },
    );
  }
}
