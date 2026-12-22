import 'package:equatable/equatable.dart';

import '../utils/date_formatter.dart';
import '../utils/number_utils.dart';

class LedgerEntry extends Equatable {
  const LedgerEntry({
    required this.date,
    required this.type,
    required this.reference,
    required this.debit,
    required this.credit,
    required this.runningBalance,
    this.note,
  });

  final DateTime date;
  final String type;
  final String reference;
  final double debit;
  final double credit;
  final double runningBalance;
  final String? note;

  LedgerEntry copyWith({
    DateTime? date,
    String? type,
    String? reference,
    double? debit,
    double? credit,
    double? runningBalance,
    String? note,
  }) {
    return LedgerEntry(
      date: date ?? this.date,
      type: type ?? this.type,
      reference: reference ?? this.reference,
      debit: debit ?? this.debit,
      credit: credit ?? this.credit,
      runningBalance: runningBalance ?? this.runningBalance,
      note: note ?? this.note,
    );
  }

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    final note = json['note'] as String?;
    return LedgerEntry(
      date: DateFormatter.parseApiStrict(json['entry_date'] ?? json['date']),
      type: json['entry_type'] as String? ?? json['type'] as String? ?? '',
      reference: json['reference'] as String? ??
          note ??
          json['reference_id'] as String? ??
          '',
      debit: NumberUtils.readDouble(json['debit']),
      credit: NumberUtils.readDouble(json['credit']),
      runningBalance: NumberUtils.readDouble(json['running_balance']),
      note: note,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String().split('T').first,
        'type': type,
        'reference': reference,
        'debit': NumberUtils.roundMoney(debit),
        'credit': NumberUtils.roundMoney(credit),
        'running_balance': NumberUtils.roundMoney(runningBalance),
        'note': note,
      };

  @override
  List<Object?> get props =>
      [date, type, reference, debit, credit, runningBalance, note];
}
