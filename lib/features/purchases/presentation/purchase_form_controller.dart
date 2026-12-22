import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/domain/payment_mode.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/number_utils.dart';
import '../../products/domain/models/product.dart';
import '../../products/presentation/product_providers.dart';
import '../../suppliers/domain/models/supplier.dart';
import '../../suppliers/presentation/supplier_providers.dart';
import '../domain/models/purchase.dart';
import '../domain/models/purchase_draft.dart';
import '../domain/models/purchase_item.dart';
import 'purchase_form_state.dart';
import 'purchase_providers.dart';

export 'purchase_form_state.dart';

class PurchaseFormController extends Notifier<PurchaseFormState> {
  @override
  PurchaseFormState build() {
    final now = DateTime.now();
    return PurchaseFormState(
      idempotencyKey: const Uuid().v4(),
      purchaseDate: DateTime(now.year, now.month, now.day),
    );
  }

  Future<void> seedSupplier(String supplierId) async {
    try {
      final supplier =
          await ref.read(supplierRepositoryProvider).getById(supplierId);
      setSupplier(supplier);
    } catch (_) {}
  }

  Future<void> loadForEdit(String purchaseId) async {
    state = state.copyWith(isLoading: true, loadError: null);
    try {
      final purchase =
          await ref.read(purchaseRepositoryProvider).getById(purchaseId);
      Supplier? supplier;
      if (purchase.supplierId != null) {
        try {
          supplier = await ref
              .read(supplierRepositoryProvider)
              .getById(purchase.supplierId!);
        } catch (_) {
          if (purchase.supplierName != null) {
            supplier = Supplier(
              id: purchase.supplierId!,
              name: purchase.supplierName!,
            );
          }
        }
      }

      final lines = <PurchaseCartLine>[];
      for (final item in purchase.items) {
        final previous = await _previousBatchPrices(item.productId);
        lines.add(
          PurchaseCartLine(
            productId: item.productId,
            productName: item.productName ?? item.productId,
            qty: item.qty,
            purchasePrice: item.purchasePrice,
            sellingPrice: item.sellingPrice,
            previousPurchasePrice: previous?.$1,
            previousSellingPrice: previous?.$2,
          ),
        );
      }

      final now = DateTime.now();
      state = PurchaseFormState(
        idempotencyKey: const Uuid().v4(),
        purchaseId: purchase.id,
        purchaseDate: purchase.purchaseDate ??
            DateTime(now.year, now.month, now.day),
        supplier: supplier,
        lines: lines,
        paymentMode: purchase.paymentMode,
        paidAmount: purchase.paidAmount,
        paidManuallyEdited: true,
        isLoading: false,
      );
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, loadError: e.userMessage);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        loadError: AppStrings.somethingWentWrong,
      );
    }
  }

  void setSupplier(Supplier? supplier) {
    state = state.copyWith(supplier: supplier, submitError: null);
  }

  void setPurchaseDate(DateTime date) {
    state = state.copyWith(
      purchaseDate: DateTime(date.year, date.month, date.day),
      submitError: null,
    );
  }

  Future<void> addProduct(Product product) async {
    final existingIndex =
        state.lines.indexWhere((l) => l.productId == product.id);
    if (existingIndex >= 0) {
      final existing = state.lines[existingIndex];
      final lines = [...state.lines];
      lines[existingIndex] = existing.copyWith(
        qty: NumberUtils.roundQty(existing.qty + 1),
      );
      state = state.copyWith(lines: lines, submitError: null);
      _syncPaidIfNeeded();
      return;
    }

    final previous = await _previousBatchPrices(product.id);
    final buy = previous?.$1 ?? 0;
    final sell = previous?.$2 ?? product.currentSellingPrice ?? 0;

    state = state.copyWith(
      lines: [
        ...state.lines,
        PurchaseCartLine(
          productId: product.id,
          productName: product.name,
          unitLabel: product.unit.name,
          qty: 1,
          purchasePrice: buy,
          sellingPrice: sell,
          previousPurchasePrice: previous?.$1,
          previousSellingPrice: previous?.$2,
        ),
      ],
      submitError: null,
    );
    _syncPaidIfNeeded();
  }

  void removeLine(int index) {
    if (index < 0 || index >= state.lines.length) return;
    final lines = [...state.lines]..removeAt(index);
    state = state.copyWith(lines: lines, submitError: null);
    _syncPaidIfNeeded();
  }

  void setQty(int index, double qty) {
    if (index < 0 || index >= state.lines.length) return;
    final lines = [...state.lines];
    lines[index] = lines[index].copyWith(qty: NumberUtils.roundQty(qty));
    state = state.copyWith(lines: lines, submitError: null);
    _syncPaidIfNeeded();
  }

  void setPurchasePrice(int index, double price) {
    if (index < 0 || index >= state.lines.length) return;
    final lines = [...state.lines];
    lines[index] = lines[index].copyWith(
      purchasePrice: NumberUtils.roundMoney(price),
    );
    state = state.copyWith(lines: lines, submitError: null);
    _syncPaidIfNeeded();
  }

  void setSellingPrice(int index, double price) {
    if (index < 0 || index >= state.lines.length) return;
    final lines = [...state.lines];
    lines[index] = lines[index].copyWith(
      sellingPrice: NumberUtils.roundMoney(price),
    );
    state = state.copyWith(lines: lines, submitError: null);
  }

  void setPaymentMode(PaymentMode mode) {
    var paid = state.paidAmount;
    var paidManual = state.paidManuallyEdited;

    if (mode == PaymentMode.credit) {
      paid = 0;
      paidManual = true;
    } else if (state.paymentMode == PaymentMode.credit) {
      paid = state.totalAmount;
      paidManual = false;
    }

    state = state.copyWith(
      paymentMode: mode,
      paidAmount: paid,
      paidManuallyEdited: paidManual,
      submitError: null,
    );
  }

  void setPaidAmount(double amount, {bool manual = true}) {
    if (state.paymentMode == PaymentMode.credit) return;
    state = state.copyWith(
      paidAmount: NumberUtils.roundMoney(amount),
      paidManuallyEdited: manual,
      submitError: null,
    );
  }

  PurchaseDraft toDraft() {
    return PurchaseDraft(
      supplierId: state.supplier!.id,
      purchaseDate: state.purchaseDate,
      items: [
        for (final line in state.lines)
          PurchaseItem(
            productId: line.productId,
            productName: line.productName,
            qty: line.qty,
            purchasePrice: line.purchasePrice,
            sellingPrice: line.sellingPrice,
          ),
      ],
      paymentMode: state.paymentMode,
      paidAmount:
          state.paymentMode == PaymentMode.credit ? 0 : state.paidAmount,
    );
  }

  Future<Purchase?> submit() async {
    if (!state.canSave) return null;
    state = state.copyWith(isSubmitting: true, submitError: null);
    try {
      final draft = toDraft();
      final repo = ref.read(purchaseRepositoryProvider);
      final Purchase purchase;
      if (state.isEditing) {
        purchase = await repo.update(state.purchaseId!, draft);
      } else {
        purchase = await repo.create(
          draft,
          idempotencyKey: state.idempotencyKey,
        );
      }
      state = state.copyWith(isSubmitting: false);
      return purchase;
    } on AppException catch (e) {
      state = state.copyWith(isSubmitting: false, submitError: e.message);
      rethrow;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        submitError: AppStrings.somethingWentWrong,
      );
      rethrow;
    }
  }

  void _syncPaidIfNeeded() {
    if (state.paymentMode == PaymentMode.credit) {
      if (state.paidAmount != 0) {
        state = state.copyWith(paidAmount: 0);
      }
      return;
    }
    if (!state.paidManuallyEdited) {
      state = state.copyWith(paidAmount: state.totalAmount);
      return;
    }
    if (state.paidAmount > state.totalAmount) {
      state = state.copyWith(paidAmount: state.totalAmount);
    }
  }

  Future<(double, double)?> _previousBatchPrices(String productId) async {
    try {
      final batches = await ref.read(productRepositoryProvider).batches(
            productId: productId,
          );
      if (batches.isEmpty) return null;
      // batchesForProduct sorts oldest-first; take the latest.
      final latest = batches.last;
      return (latest.purchasePrice, latest.sellingPrice);
    } catch (_) {
      return null;
    }
  }
}

final purchaseFormControllerProvider =
    NotifierProvider.autoDispose<PurchaseFormController, PurchaseFormState>(
  PurchaseFormController.new,
);
