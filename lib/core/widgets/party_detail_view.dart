import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_spacing.dart';
import 'gradient_app_bar.dart';
import 'hero_card.dart';
import 'pill_tabs.dart';
import 'primary_button.dart';

/// Shared customer / supplier detail layout (prototype `pd()`): hero card
/// with the outstanding amount, action buttons, then pill tabs.
class PartyDetailView extends StatelessWidget {
  const PartyDetailView({
    super.key,
    required this.title,
    required this.name,
    required this.phone,
    required this.village,
    required this.amountLabel,
    required this.amount,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
    required this.onCall,
    required this.onEdit,
    required this.editTooltip,
    required this.onDelete,
    required this.tabLabels,
    required this.tabViews,
  });

  final String title;
  final String name;
  final String? phone;
  final String? village;
  final String amountLabel;
  final double amount;
  final String primaryLabel;

  /// Null disables the button (nothing outstanding).
  final VoidCallback? onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;
  final VoidCallback onCall;
  final VoidCallback onEdit;
  final String editTooltip;
  final VoidCallback onDelete;
  final List<String> tabLabels;
  final List<Widget> tabViews;

  @override
  Widget build(BuildContext context) {
    final hasPhone = phone != null && phone!.isNotEmpty;
    final contact = [
      if (hasPhone) phone!,
      if (village != null && village!.isNotEmpty) village!,
    ].join(' · ');

    return DefaultTabController(
      length: tabLabels.length,
      child: Scaffold(
        appBar: GradientAppBar(
          title: Text(title),
          actions: [
            if (hasPhone)
              IconButton(
                tooltip: AppStrings.call,
                onPressed: onCall,
                icon: const Icon(Icons.call_outlined),
              ),
            IconButton(
              tooltip: editTooltip,
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: AppStrings.delete,
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HeroCard(
                    onTap: hasPhone ? onCall : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HeroTitle(name),
                        if (contact.isNotEmpty) HeroLabel(contact),
                        const SizedBox(height: 8),
                        HeroLabel(amountLabel),
                        HeroValue(amount: amount),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          label: primaryLabel,
                          onPressed: onPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onSecondary,
                          child: Text(
                            secondaryLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  PillTabBar(labels: tabLabels),
                ],
              ),
            ),
            Expanded(child: TabBarView(children: tabViews)),
          ],
        ),
      ),
    );
  }
}
