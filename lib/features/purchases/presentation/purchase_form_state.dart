import '../../../core/constants/app_strings.dart';
import '../../../core/domain/payment_mode.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/number_utils.dart';
import '../../suppliers/domain/models/supplier.dart';

class PurchaseCartLine {
  const PurchaseCartLine({
    required this.productId,
    required this.productName,
    this.unitLabel = 'bag',
    this.qty = 1,
    this.purchasePrice = 0,
    this.sellingPrice = 0,
    this.previousPurchasePrice,
    this.previousSellingPrice,
  });

  final String productId;
  final String productName;
  final String unitLabel;
  final double qty;
  final double purchasePrice;
  final double sellingPrice;
  final double? previousPurchasePrice;
  final double? previousSellingPrice;

  double get lineTotal =>
      NumberUtils.roundMoney(qty * purchasePrice);

  bool get sellingBelowPurchase =>
      NumberUtils.roundMoney(sellingPrice) <
      NumberUtils.roundMoney(purchasePrice);

  PurchaseCartLine copyWith({
    String? productId,
    String? productName,
    String? unitLabel,
    double? qty,
    double? purchasePrice,
    double? sellingPrice,
    Object? previousPurchasePrice = _unset,
    Object? previousSellingPrice = _unset,
  }) {
    return PurchaseCartLine(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      unitLabel: unitLabel ?? this.unitLabel,
      qty: qty ?? this.qty,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      previousPurchasePrice: identical(previousPurchasePrice, _unset)
          ? this.previousPurchasePrice
          : previousPurchasePrice as double?,
      previousSellingPrice: identical(previousSellingPrice, _unset)
          ? this.previousSellingPrice
          : previousSellingPrice as double?,
    );
  }

  static const Object _unset = Object();
}

class PurchaseFormState {
  const PurchaseFormState({
    required this.idempotencyKey,
    required this.purchaseDate,
    this.purchaseId,
    this.supplier,
    this.lines = const [],
    this.paymentMode = PaymentMode.cash,
    this.paidAmount = 0,
    this.paidManuallyEdited = false,
    this.isLoading = false,
    this.isSubmitting = false,
    this.submitError,
    this.loadError,
  });

  final String idempotencyKey;
  final String? purchaseId;
  final DateTime purchaseDate;
  final Supplier? supplier;
  final List<PurchaseCartLine> lines;
  final PaymentMode paymentMode;
  final double paidAmount;
  final bool paidManuallyEdited;
  final bool isLoading;
  final bool isSubmitting;
  final String? submitError;
  final String? loadError;

  bool get isEditing => purchaseId != null;

  bool get hasItems => lines.isNotEmpty;

  double get totalAmount => NumberUtils.roundMoney(
        lines.fold<double>(0, (sum, line) => sum + line.lineTotal),
      );

  double get dueAmount => NumberUtils.roundMoney(totalAmount - paidAmount);

  bool get canSave {
    if (isSubmitting || isLoading) return false;
    if (supplier == null) return false;
    if (!hasItems) return false;
    if (lines.any((l) => l.qty <= 0 || l.purchasePrice < 0 || l.sellingPrice < 0)) {
      return false;
    }
    return paymentValidationError == null;
  }

  String? get paymentValidationError {
    final total = totalAmount;
    final paid = NumberUtils.roundMoney(paidAmount);

    if (paymentMode == PaymentMode.credit) {
      return null;
    }

    if (paid < 0 || paid > total + 1e-9) {
      return AppStrings.invalidPaidAmount(CurrencyFormatter.format(total));
    }
    return null;
  }

  PurchaseFormState copyWith({
    String? idempotencyKey,
    Object? purchaseId = _unset,
    DateTime? purchaseDate,
    Object? supplier = _unset,
    List<PurchaseCartLine>? lines,
    PaymentMode? paymentMode,
    double? paidAmount,
    bool? paidManuallyEdited,
    bool? isLoading,
    bool? isSubmitting,
    Object? submitError = _unset,
    Object? loadError = _unset,
  }) {
    return PurchaseFormState(
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      purchaseId: identical(purchaseId, _unset)
          ? this.purchaseId
          : purchaseId as String?,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      supplier:
          identical(supplier, _unset) ? this.supplier : supplier as Supplier?,
      lines: lines ?? this.lines,
      paymentMode: paymentMode ?? this.paymentMode,
      paidAmount: paidAmount ?? this.paidAmount,
      paidManuallyEdited: paidManuallyEdited ?? this.paidManuallyEdited,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitError: identical(submitError, _unset)
          ? this.submitError
          : submitError as String?,
      loadError:
          identical(loadError, _unset) ? this.loadError : loadError as String?,
    );
  }

  static const Object _unset = Object();
}
