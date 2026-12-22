import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../books/presentation/book_providers.dart';
import '../../customers/presentation/customer_providers.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../reports/presentation/report_providers.dart';
import '../../suppliers/presentation/supplier_providers.dart';
import '../data/api_payment_repository.dart';
import '../domain/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return ApiPaymentRepository(ref.watch(dioProvider));
});

/// Invalidates dashboard, books, and party data after a party payment.
void invalidateAfterPaymentMutation(
  WidgetRef ref, {
  String? customerId,
  String? supplierId,
}) {
  ref.invalidate(dashboardProvider);
  ref.invalidate(creditBookProvider);
  ref.invalidate(bookLedgerProvider(BookLedgerKind.cash));
  ref.invalidate(bookLedgerProvider(BookLedgerKind.upi));

  if (customerId != null && customerId.isNotEmpty) {
    ref.invalidate(customersListProvider);
    ref.invalidate(customerDetailProvider(customerId));
    ref.invalidate(customerLedgerProvider(customerId));
  }

  if (supplierId != null && supplierId.isNotEmpty) {
    ref.invalidate(suppliersListProvider);
    ref.invalidate(supplierDetailProvider(supplierId));
    ref.invalidate(supplierLedgerProvider(supplierId));
  }

  invalidateReportProviders(ref);
}
