import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/gradient_app_bar.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static const _tiles = <_ReportTileData>[
    _ReportTileData(
      label: AppStrings.salesSummary,
      emoji: '🧾',
      path: 'sales-summary',
    ),
    _ReportTileData(
      label: AppStrings.purchaseSummary,
      emoji: '🚚',
      path: 'purchase-summary',
    ),
    _ReportTileData(
      label: AppStrings.profitReport,
      emoji: '📈',
      path: 'profit',
    ),
    _ReportTileData(
      label: AppStrings.topProducts,
      emoji: '📦',
      path: 'top-products',
    ),
    _ReportTileData(
      label: AppStrings.topCustomers,
      emoji: '🧑‍🌾',
      path: 'top-customers',
    ),
    _ReportTileData(
      label: AppStrings.duesReport,
      emoji: '💸',
      path: 'dues',
    ),
    _ReportTileData(
      label: AppStrings.lowStockReport,
      emoji: '⚠️',
      path: 'low-stock',
    ),
    _ReportTileData(
      label: AppStrings.stockValuation,
      emoji: '💰',
      path: 'stock-valuation',
    ),
    _ReportTileData(
      label: AppStrings.batchWiseSales,
      emoji: '🗂️',
      path: 'batch-wise-sales',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final chip = Color.alphaBlend(
      AppColors.lime.withValues(alpha: AppColors.isDark(context) ? 0.18 : 0.45),
      AppColors.cardOf(context),
    );

    return Scaffold(
      appBar: GradientAppBar(title: const Text(AppStrings.reports)),
      body: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 112,
        ),
        itemCount: _tiles.length,
        itemBuilder: (context, index) {
          final tile = _tiles[index];
          return AnimatedEntrance(
            index: index,
            child: AppCard(
              onTap: () => context.push('/more/reports/${tile.path}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: chip,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      tile.emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    tile.label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReportTileData {
  const _ReportTileData({
    required this.label,
    required this.emoji,
    required this.path,
  });

  final String label;
  final String emoji;
  final String path;
}
