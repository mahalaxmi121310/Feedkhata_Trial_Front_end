import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/domain/payment_mode.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/number_utils.dart';
import '../../customers/domain/models/customer.dart';
import '../../customers/presentation/customer_providers.dart';
import '../../products/domain/models/product.dart';
import '../domain/models/sale.dart';
import '../domain/models/sale_draft.dart';
import '../domain/models/sale_item_draft.dart';
import 'sale_form_state.dart';
import 'sale_preview_helpers.dart';
import 'sale_providers.dart';

export 'sale_form_state.dart';

class SaleFormController extends Notifier<SaleFormState> {
  Timer? _previewDebounce;
  int _previewRequestId = 0;

  @override
  SaleFormState build() {
    ref.onDispose(() => _previewDebounce?.cancel());
    final now = DateTime.now();
    return SaleFormState(
      idempotencyKey: const Uuid().v4(),
      saleDate: DateTime(now.year, now.month, now.day),
    );
  }

  Future<void> seedCustomer(String customerId) async {
    try {
      final customer =
          await ref.read(customerRepositoryProvider).getById(customerId);
      setCustomer(customer);
    } catch (_) {}
  }

  void setCustomer(Customer? customer) {
    var mode = state.paymentMode;
    var paid = state.paidAmount;
    var paidManual = state.paidManuallyEdited;

    if (customer == null && mode == PaymentMode.credit) {
      mode = PaymentMode.cash;
      paid = state.totalAmount;
      paidManual = false;
    }

    state = state.copyWith(
      customer: customer,
      paymentMode: mode,
      paidAmount: paid,
      paidManuallyEdited: paidManual,
      submitError: null,
    );
    _syncWalkInPaid();
    _schedulePreview();
  }

  void setSaleDate(DateTime date) {
    state = state.copyWith(
      saleDate: DateTime(date.year, date.month, date.day),
      submitError: null,
    );
    _schedulePreview();
  }

  void addProduct(Product product) {
    final existingIndex =
        state.lines.indexWhere((l) => l.productId == product.id);
    if (existingIndex >= 0) {
      final existing = state.lines[existingIndex];
      final lines = [...state.lines];
      lines[existingIndex] = existing.copyWith(
        qty: NumberUtils.roundQty(existing.qty + 1),
      );
      state = state.copyWith(lines: lines, submitError: null);
    } else {
      state = state.copyWith(
        lines: [
          ...state.lines,
          SaleCartLine(
            productId: product.id,
            productName: product.name,
            availableStock: product.totalStock,
            unitLabel: product.unit.name,
            currentPrice: product.currentSellingPrice,
            qty: 1,
            previewRate: product.currentSellingPrice,
            lineTotal: NumberUtils.roundMoney(
              product.currentSellingPrice ?? 0,
            ),
          ),
        ],
        submitError: null,
      );
    }
    _schedulePreview();
  }

  void removeLine(int index) {
    if (index < 0 || index >= state.lines.length) return;
    final lines = [...state.lines]..removeAt(index);
    if (lines.isEmpty) {
      state = state.copyWith(
        lines: lines,
        preview: null,
        previewError: null,
        isPreviewLoading: false,
        paidAmount: 0,
        paidManuallyEdited: false,
        submitError: null,
      );
      return;
    }
    state = state.copyWith(lines: lines, submitError: null);
    _schedulePreview();
  }

  void setQty(int index, double qty) {
    if (index < 0 || index >= state.lines.length) return;
    final lines = [...state.lines];
    lines[index] = lines[index].copyWith(
      qty: NumberUtils.roundQty(qty),
      insufficientAvailable: null,
    );
    state = state.copyWith(lines: lines, submitError: null);
    _schedulePreview();
  }

  void setOverrideRate(int index, double? rate) {
    if (index < 0 || index >= state.lines.length) return;
    final lines = [...state.lines];
    final line = lines[index];
    if (rate == null) {
      lines[index] = line.copyWith(overrideRate: null);
    } else {
      final rounded = NumberUtils.roundMoney(rate);
      final auto = line.previewRate ?? line.currentPrice;
      if (auto != null &&
          NumberUtils.roundMoney(auto) == rounded &&
          !line.isRateOverridden) {
        lines[index] = line.copyWith(overrideRate: null);
      } else {
        lines[index] = line.copyWith(overrideRate: rounded);
      }
    }
    state = state.copyWith(lines: lines, submitError: null);
    _schedulePreview();
  }

  void setDiscount(double discount) {
    state = state.copyWith(
      discount: NumberUtils.roundMoney(discount),
      submitError: null,
    );
    _schedulePreview();
  }

  void setPaymentMode(PaymentMode mode) {
    if (state.isWalkIn && mode == PaymentMode.credit) return;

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
    _syncWalkInPaid();
  }

  void setPaidAmount(double amount, {bool manual = true}) {
    if (state.paymentMode == PaymentMode.credit) return;
    state = state.copyWith(
      paidAmount: NumberUtils.roundMoney(amount),
      paidManuallyEdited: manual,
      submitError: null,
    );
  }

  void toggleProfitExpanded() {
    state = state.copyWith(profitExpanded: !state.profitExpanded);
  }

  SaleDraft toDraft() {
    return SaleDraft(
      customerId: state.customer?.id,
      saleDate: state.saleDate,
      items: [
        for (final line in state.lines)
          SaleItemDraft(
            productId: line.productId,
            qty: line.qty,
            overrideRate: line.overrideRate,
          ),
      ],
      discount: state.discount,
      paymentMode: state.paymentMode,
      paidAmount:
          state.paymentMode == PaymentMode.credit ? 0 : state.paidAmount,
    );
  }

  Future<Sale?> submit() async {
    if (!state.canSave) return null;
    state = state.copyWith(isSubmitting: true, submitError: null);
    try {
      final sale = await ref.read(saleRepositoryProvider).create(
            toDraft(),
            idempotencyKey: state.idempotencyKey,
          );
      state = state.copyWith(isSubmitting: false);
      return sale;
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

  void _syncWalkInPaid() {
    if (!state.isWalkIn) return;
    if (state.paymentMode == PaymentMode.credit) return;
    state = state.copyWith(
      paidAmount: state.totalAmount,
      paidManuallyEdited: false,
    );
  }

  void _schedulePreview() {
    _previewDebounce?.cancel();
    if (state.lines.isEmpty) {
      state = state.copyWith(
        isPreviewLoading: false,
        preview: null,
        previewError: null,
      );
      return;
    }
    state = state.copyWith(isPreviewLoading: true, previewError: null);
    _previewDebounce = Timer(AppDurations.previewDebounce, _runPreview);
  }

  Future<void> _runPreview() async {
    final requestId = ++_previewRequestId;
    if (state.lines.isEmpty) return;

    try {
      final sale =
          await ref.read(saleRepositoryProvider).preview(toDraft());
      if (requestId != _previewRequestId) return;

      final lines = mergePreviewIntoLines(state.lines, sale);
      var paid = state.paidAmount;
      var paidManual = state.paidManuallyEdited;

      if (state.paymentMode == PaymentMode.credit) {
        paid = 0;
      } else if (state.isWalkIn || !paidManual) {
        paid = sale.totalAmount;
        paidManual = false;
      } else if (paid > sale.totalAmount) {
        paid = sale.totalAmount;
      }

      state = state.copyWith(
        lines: lines,
        preview: sale,
        isPreviewLoading: false,
        previewError: null,
        paidAmount: paid,
        paidManuallyEdited: paidManual,
      );
    } on BusinessException catch (e) {
      if (requestId != _previewRequestId) return;
      if (e.code == BusinessException.insufficientStock) {
        state = state.copyWith(
          lines: applyInsufficientStock(state.lines, e),
          isPreviewLoading: false,
          preview: null,
          previewError: e.message,
        );
        return;
      }
      state = state.copyWith(
        isPreviewLoading: false,
        preview: null,
        previewError: e.message,
      );
    } on AppException catch (e) {
      if (requestId != _previewRequestId) return;
      state = state.copyWith(
        isPreviewLoading: false,
        preview: null,
        previewError: e.message,
      );
    } catch (_) {
      if (requestId != _previewRequestId) return;
      state = state.copyWith(
        isPreviewLoading: false,
        preview: null,
        previewError: AppStrings.previewFailed,
      );
    }
  }
}

final saleFormControllerProvider =
    NotifierProvider.autoDispose<SaleFormController, SaleFormState>(
  SaleFormController.new,
);
