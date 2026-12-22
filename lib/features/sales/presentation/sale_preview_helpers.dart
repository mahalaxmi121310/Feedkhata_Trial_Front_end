import '../../../core/errors/app_exception.dart';
import '../../../core/utils/number_utils.dart';
import '../domain/models/sale.dart';
import '../domain/models/sale_allocation.dart';
import '../domain/models/sale_item.dart';
import 'sale_form_state.dart';

List<SaleCartLine> mergePreviewIntoLines(
  List<SaleCartLine> lines,
  Sale sale,
) {
  final byProduct = <String, SaleItem>{
    for (final item in sale.items) item.productId: item,
  };
  return [
    for (final line in lines)
      if (byProduct[line.productId] case final item?)
        line.copyWith(
          lineTotal: item.lineTotal,
          allocations: item.allocations,
          previewRate: rateFromAllocations(item.allocations),
          insufficientAvailable: null,
        )
      else
        line.copyWith(
          allocations: const [],
          insufficientAvailable: null,
        ),
  ];
}

double? rateFromAllocations(List<SaleAllocation> allocations) {
  if (allocations.isEmpty) return null;
  final first = NumberUtils.roundMoney(allocations.first.rate);
  final allSame = allocations.every(
    (a) => NumberUtils.roundMoney(a.rate) == first,
  );
  return allSame ? first : null;
}

List<SaleCartLine> applyInsufficientStock(
  List<SaleCartLine> lines,
  BusinessException error,
) {
  final availableByIndex = <int, double?>{};

  void readField(Object? field, Object? available) {
    if (field is! String) return;
    final match = RegExp(r'items\[(\d+)\]').firstMatch(field);
    final index = match == null ? null : int.tryParse(match.group(1)!);
    if (index == null) return;
    availableByIndex[index] = NumberUtils.readDoubleOrNull(available);
  }

  final details = error.details;
  final rawItems = details?['items'];
  if (rawItems is List) {
    for (final item in rawItems) {
      if (item is Map) readField(item['field'], item['available']);
    }
  }
  if (availableByIndex.isEmpty) {
    readField(details?['field'], details?['available']);
  }

  return [
    for (var i = 0; i < lines.length; i++)
      lines[i].copyWith(
        allocations: const [],
        insufficientAvailable: availableByIndex[i],
      ),
  ];
}
