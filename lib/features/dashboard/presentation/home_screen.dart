import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/models/dashboard_data.dart';
import 'dashboard_providers.dart';
import 'widgets/dashboard_hero_card.dart';
import 'widgets/dashboard_low_stock_list.dart';
import 'widgets/dashboard_quick_actions.dart';
import 'widgets/dashboard_recent_list.dart';
import 'widgets/dashboard_skeleton.dart';
import 'widgets/dashboard_stat_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _errorMessage(Object error) {
    if (error is AppException) return error.userMessage;
    return AppStrings.somethingWentWrong;
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(dashboardProvider);
    await ref.read(dashboardProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(shopSettingsProvider);
    final dashboardAsync = ref.watch(dashboardProvider);
    final shopName = settingsAsync.asData?.value.name;
    final ownerName = settingsAsync.asData?.value.ownerName;
    final lowStockCount = dashboardAsync.asData?.value.lowStockCount ?? 0;

    return Scaffold(
      appBar: GradientAppBar(
        title: Text(
          shopName?.trim().isNotEmpty == true ? shopName! : AppStrings.appName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          _BellButton(
            count: lowStockCount,
            onPressed: () {
              if (lowStockCount > 0) {
                context.push('/more/reports/low-stock');
              } else {
                AppSnackbar.success(context, AppStrings.noNotifications);
              }
            },
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: dashboardAsync.when(
        loading: () => const DashboardSkeleton(),
        error: (error, _) => ErrorState(
          message: _errorMessage(error),
          onRetry: () => ref.invalidate(dashboardProvider),
        ),
        data: (data) => RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: _DashboardBody(data: data, ownerName: ownerName),
        ),
      ),
    );
  }
}

/// 🔔 with a small count badge for low-stock alerts.
class _BellButton extends StatelessWidget {
  const _BellButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: count > 0
          ? AppStrings.lowStockNotice(count)
          : AppStrings.notifications,
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 9 ? '9+' : '$count'),
        backgroundColor: AppColors.error,
        textColor: Colors.white,
        child: const Text('🔔', style: TextStyle(fontSize: 20)),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.data, this.ownerName});

  final DashboardData data;
  final String? ownerName;

  String _salutation() {
    final h = DateTime.now().hour;
    if (h < 12) return AppStrings.goodMorning;
    if (h < 17) return AppStrings.goodAfternoon;
    return AppStrings.goodEvening;
  }

  String? _firstName() {
    final name = ownerName?.trim();
    if (name == null || name.isEmpty) return null;
    return name.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trend = ref.watch(dashboardTrendProvider).asData?.value;
    final footer = trend == null
        ? AppStrings.sevenDayTrend
        : '${AppStrings.transactionsToday(trend.todayCount)} · '
            '${AppStrings.sevenDayTrend}';

    final cards = <DashboardStatCard>[
      DashboardStatCard(
        label: AppStrings.totalDues,
        value: data.totalDues,
        emoji: '💸',
        tint: AppColors.error,
        valueColor: data.totalDues > 0 ? AppColors.error : null,
        onTap: () => context.go('/more/books?tab=credit'),
      ),
      DashboardStatCard(
        label: AppStrings.cashBalance,
        value: data.cashBalance,
        emoji: '💵',
        tint: AppColors.info,
        onTap: () => context.go('/more/books?tab=cash'),
      ),
      DashboardStatCard(
        label: AppStrings.monthProfit,
        value: data.monthProfit,
        emoji: '📈',
        tint: AppColors.primaryLight,
        valueColor: data.monthProfit < 0 ? AppColors.error : AppColors.success,
        onTap: () => context.push('/more/reports/profit'),
      ),
      DashboardStatCard(
        label: AppStrings.lowStock,
        value: data.lowStockCount,
        emoji: '⚠️',
        tint: AppColors.warning,
        valueColor: AppColors.warning,
        isCount: true,
        onTap: () => context.push('/more/reports/low-stock'),
      ),
      DashboardStatCard(
        label: AppStrings.upiBalance,
        value: data.upiBalance,
        emoji: '📲',
        tint: AppColors.teal,
        onTap: () => context.go('/more/books?tab=upi'),
      ),
      DashboardStatCard(
        label: AppStrings.stockValue,
        value: data.stockValue,
        emoji: '📦',
        tint: AppColors.primary,
        onTap: () => context.push('/more/reports/stock-valuation'),
      ),
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        AnimatedEntrance(
          child: DashboardHeroCard(
            greeting: AppStrings.greeting(_salutation(), _firstName()),
            label: AppStrings.todaySales,
            value: data.todaySales,
            footer: footer,
            trend: trend?.daily,
            onTap: () => context.go('/sales'),
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 118,
          ),
          itemBuilder: (context, index) =>
              AnimatedEntrance(index: index + 1, child: cards[index]),
        ),
        const SizedBox(height: 16),
        const AnimatedEntrance(index: 7, child: DashboardQuickActions()),
        const SizedBox(height: 12),
        AnimatedEntrance(
          index: 8,
          child: DashboardRecentList(transactions: data.recentTransactions),
        ),
        const SizedBox(height: 12),
        AnimatedEntrance(
          index: 9,
          child: DashboardLowStockList(products: data.lowStockProducts),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
