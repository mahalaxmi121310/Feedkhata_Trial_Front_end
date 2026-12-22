import 'package:flutter/material.dart';

import '../../../../core/utils/number_utils.dart';
import '../../domain/models/sale_allocation.dart';

/// Formats server FIFO allocations as "100 @ 100 + 20 @ 120".
String formatSaleAllocations(List<SaleAllocation> allocations) {
  if (allocations.isEmpty) return '';
  return allocations.map((a) {
    final qty = _fmtQty(a.qty);
    final rate = _fmtMoney(a.rate);
    return '$qty @ $rate';
  }).join(' + ');
}

String _fmtQty(double value) {
  final rounded = NumberUtils.roundQty(value);
  if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
  return rounded.toString();
}

String _fmtMoney(double value) {
  final rounded = NumberUtils.roundMoney(value);
  if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
  return rounded.toStringAsFixed(2);
}

class SaleAllocationText extends StatelessWidget {
  const SaleAllocationText({super.key, required this.allocations});

  final List<SaleAllocation> allocations;

  @override
  Widget build(BuildContext context) {
    if (allocations.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Text(
      formatSaleAllocations(allocations),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
