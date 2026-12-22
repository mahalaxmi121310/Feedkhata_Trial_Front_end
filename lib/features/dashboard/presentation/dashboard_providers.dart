import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../reports/presentation/report_providers.dart';
import '../data/api_dashboard_repository.dart';
import '../domain/dashboard_repository.dart';
import '../domain/models/dashboard_data.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return ApiDashboardRepository(ref.watch(dioProvider));
});

final dashboardProvider = FutureProvider.autoDispose<DashboardData>((ref) {
  return ref.watch(dashboardRepositoryProvider).getDashboard();
});

/// Sales per day for the last 7 days (oldest first) and today's sale count,
/// for the Home hero sparkline and footer.
class DashboardTrend {
  const DashboardTrend({required this.daily, required this.todayCount});

  final List<double> daily;
  final int todayCount;
}

/// Built from `/reports/profit` (daily revenue) and `/reports/sales-summary`
/// for today. Re-runs whenever [dashboardProvider] is invalidated. Returns
/// null on failure so the hero simply hides the trend.
final dashboardTrendProvider =
    FutureProvider.autoDispose<DashboardTrend?>((ref) async {
  try {
    await ref.watch(dashboardProvider.future);
    final repo = ref.watch(reportRepositoryProvider);
    final today = reportDateOnly(DateTime.now());
    final from = DateTime(today.year, today.month, today.day - 6);
    final (profit, summary) = await (
      repo.profit(from: from, to: today),
      repo.salesSummary(from: today, to: today),
    ).wait;
    final byDay = <DateTime, double>{
      for (final p in profit.daily) reportDateOnly(p.date): p.revenue,
    };
    return DashboardTrend(
      daily: [
        for (var i = 0; i < 7; i++)
          byDay[DateTime(from.year, from.month, from.day + i)] ?? 0,
      ],
      todayCount: summary.saleCount,
    );
  } catch (_) {
    return null;
  }
});
