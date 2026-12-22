import '../../../core/constants/app_strings.dart';
import '../../../core/domain/payment_mode.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/number_utils.dart';
import '../../customers/domain/models/customer.dart';
import '../domain/models/sale.dart';
import '../domain/models/sale_allocation.dart';

class SaleCartLine {
  const SaleCartLine({
    required this.productId,
    required this.productName,
    required this.availableStock,
    this.unitLabel = 'bag',
    this.currentPrice,
    this.qty = 1,
    this.overrideRate,
    this.previewRate,
    this.lineTotal = 0,
    this.allocations = const [],
    this.insufficientAvailable,
  });

  final String productId;
  final String productName;
  final double availableStock;
  final String unitLabel;
  final double? currentPrice;
  final double qty;
  final double? overrideRate;
  final double? previewRate;
  final double lineTotal;
  final List<SaleAllocation> allocations;
  final double? insufficientAvailable;

  bool get isRateOverridden => overrideRate != null;

  double? get displayRate => overrideRate ?? previewRate ?? currentPrice;

  bool get exceedsStock =>
      NumberUtils.roundQty(qty) > NumberUtils.roundQty(availableStock);

  SaleCartLine copyWith({
    String? productId,
    String? productName,
    double? availableStock,
    String? unitLabel,
    Object? currentPrice = _unset,
    double? qty,
    Object? overrideRate = _unset,
    Object? previewRate = _unset,
    double? lineTotal,
    List<SaleAllocation>? allocations,
    Object? insufficientAvailable = _unset,
  }) {
    return SaleCartLine(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      availableStock: availableStock ?? this.availableStock,
      unitLabel: unitLabel ?? this.unitLabel,
      currentPrice: identical(currentPrice, _unset)
          ? this.currentPrice
          : currentPrice as double?,
      qty: qty ?? this.qty,
      overrideRate: identical(overrideRate, _unset)
          ? this.overrideRate
          : overrideRate as double?,
      previewRate: identical(previewRate, _unset)
          ? this.previewRate
          : previewRate as double?,
      lineTotal: lineTotal ?? this.lineTotal,
      allocations: allocations ?? this.allocations,
      insufficientAvailable: identical(insufficientAvailable, _unset)
          ? this.insufficientAvailable
          : insufficientAvailable as double?,
    );
  }

  static const Object _unset = Object();
}

class SaleFormState {
  const SaleFormState({
    required this.idempotencyKey,
    required this.saleDate,
    this.customer,
    this.lines = const [],
    this.discount = 0,
    this.paymentMode = PaymentMode.cash,
    this.paidAmount = 0,
    this.paidManuallyEdited = false,
    this.isPreviewLoading = false,
    this.preview,
    this.previewError,
    this.isSubmitting = false,
    this.submitError,
    this.profitExpanded = false,
  });

  final String idempotencyKey;
  final DateTime saleDate;
  final Customer? customer;
  final List<SaleCartLine> lines;
  final double discount;
  final PaymentMode paymentMode;
  final double paidAmount;
  final bool paidManuallyEdited;
  final bool isPreviewLoading;
  final Sale? preview;
  final String? previewError;
  final bool isSubmitting;
  final String? submitError;
  final bool profitExpanded;

  bool get isWalkIn => customer == null;

  bool get hasItems => lines.isNotEmpty;

  double get subtotal =>
      preview?.subtotal ??
      NumberUtils.roundMoney(
        lines.fold<double>(0, (s, l) => s + l.lineTotal),
      );

  double get totalAmount {
    if (preview != null) return preview!.totalAmount;
    return NumberUtils.roundMoney(subtotal - discount);
  }

  double get dueAmount => NumberUtils.roundMoney(totalAmount - paidAmount);

  double get profit => preview?.profit ?? 0;

  bool get canSave {
    if (isSubmitting || isPreviewLoading) return false;
    if (!hasItems) return false;
    if (preview == null) return false;
    if (previewError != null) return false;
    if (lines.any((l) => l.qty <= 0 || l.insufficientAvailable != null)) {
      return false;
    }
    if (discount < 0 || discount > subtotal + 1e-9) return false;
    return paymentValidationError == null;
  }

  String? get paymentValidationError {
    final total = totalAmount;
    final paid = NumberUtils.roundMoney(paidAmount);

    if (paymentMode == PaymentMode.credit) {
      if (isWalkIn) return AppStrings.customerRequiredForCredit;
      return null;
    }

    if (paid < 0 || paid > total + 1e-9) {
      return AppStrings.invalidPaidAmount(CurrencyFormatter.format(total));
    }

    if (isWalkIn && (paid - total).abs() > 1e-9) {
      return AppStrings.walkInMustPayFull;
    }

    if (paid < total - 1e-9 && customer == null) {
      return AppStrings.customerRequiredForDue;
    }
    return null;
  }

  SaleFormState copyWith({
    String? idempotencyKey,
    DateTime? saleDate,
    Object? customer = _unset,
    List<SaleCartLine>? lines,
    double? discount,
    PaymentMode? paymentMode,
    double? paidAmount,
    bool? paidManuallyEdited,
    bool? isPreviewLoading,
    Object? preview = _unset,
    Object? previewError = _unset,
    bool? isSubmitting,
    Object? submitError = _unset,
    bool? profitExpanded,
  }) {
    return SaleFormState(
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      saleDate: saleDate ?? this.saleDate,
      customer:
          identical(customer, _unset) ? this.customer : customer as Customer?,
      lines: lines ?? this.lines,
      discount: discount ?? this.discount,
      paymentMode: paymentMode ?? this.paymentMode,
      paidAmount: paidAmount ?? this.paidAmount,
      paidManuallyEdited: paidManuallyEdited ?? this.paidManuallyEdited,
      isPreviewLoading: isPreviewLoading ?? this.isPreviewLoading,
      preview: identical(preview, _unset) ? this.preview : preview as Sale?,
      previewError: identical(previewError, _unset)
          ? this.previewError
          : previewError as String?,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitError: identical(submitError, _unset)
          ? this.submitError
          : submitError as String?,
      profitExpanded: profitExpanded ?? this.profitExpanded,
    );
  }

  static const Object _unset = Object();
}
