import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/pill_tabs.dart';
import 'book_providers.dart';
import 'widgets/cash_upi_book_tab.dart';
import 'widgets/credit_book_tab.dart';

class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key, this.initialTab});

  /// Query value from `/more/books?tab=cash|upi|credit`.
  final String? initialTab;

  int get _initialIndex => switch (initialTab) {
        'upi' => 1,
        'credit' => 2,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: _initialIndex,
      child: Scaffold(
        appBar: GradientAppBar(title: const Text(AppStrings.books)),
        body: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                0,
              ),
              child: PillTabBar(
                labels: [AppStrings.cash, AppStrings.upi, AppStrings.credit],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  CashUpiBookTab(kind: BookLedgerKind.cash),
                  CashUpiBookTab(kind: BookLedgerKind.upi),
                  CreditBookTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
