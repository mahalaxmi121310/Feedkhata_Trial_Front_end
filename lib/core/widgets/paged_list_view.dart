import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_spacing.dart';
import 'empty_state.dart';
import 'error_state.dart';
import 'list_row.dart';
import 'loading_view.dart';

/// List helper with pull-to-refresh, load-more, and loading/empty/error states.
class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.onRefresh,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.errorMessage,
    this.onRetry,
    this.onLoadMore,
    this.emptyMessage = AppStrings.noData,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyEmoji,
    this.padding,
    this.separatorBuilder,
    this.grouped = false,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Future<void> Function() onRefresh;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onLoadMore;
  final String emptyMessage;
  final IconData emptyIcon;
  final String? emptyEmoji;
  final EdgeInsetsGeometry? padding;
  final Widget Function(BuildContext context, int index)? separatorBuilder;

  /// Renders the items as rows of one continuous card with dividers.
  final bool grouped;

  @override
  Widget build(BuildContext context) {
    if (isLoading && items.isEmpty) {
      return const LoadingView();
    }

    if (errorMessage != null && items.isEmpty) {
      return ErrorState(message: errorMessage!, onRetry: onRetry);
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height *
                  AppSizes.emptyListFraction,
              child: EmptyState(
                message: emptyMessage,
                icon: emptyIcon,
                emoji: emptyEmoji,
              ),
            ),
          ],
        ),
      );
    }

    final showFooter = hasMore || isLoadingMore;
    final itemCount = items.length + (showFooter ? 1 : 0);
    final useSeparators = separatorBuilder != null && !grouped;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (onLoadMore == null || !hasMore || isLoadingMore) return false;
          if (notification.metrics.extentAfter < AppSizes.loadMoreExtent) {
            onLoadMore!();
          }
          return false;
        },
        child: useSeparators
            ? ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: padding ?? const EdgeInsets.all(AppSpacing.md),
                itemCount: itemCount,
                separatorBuilder: (context, index) {
                  if (index >= items.length - 1) {
                    return const SizedBox.shrink();
                  }
                  return separatorBuilder!(context, index);
                },
                itemBuilder: _buildItem,
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: padding ?? const EdgeInsets.all(AppSpacing.md),
                itemCount: itemCount,
                itemBuilder: _buildItem,
              ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, int index) {
    if (index >= items.length) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Center(
          child: isLoadingMore
              ? const SizedBox(
                  width: AppSizes.progressMd,
                  height: AppSizes.progressMd,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : TextButton(
                  onPressed: onLoadMore,
                  child: const Text(AppStrings.loadMore),
                ),
        ),
      );
    }
    final child = itemBuilder(context, items[index], index);
    if (!grouped) return child;
    return GroupedRow(
      isFirst: index == 0,
      isLast: index == items.length - 1,
      child: child,
    );
  }
}
