import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../utils/date_formatter.dart';
import 'app_text_field.dart';

class DatePickerField extends StatefulWidget {
  const DatePickerField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.helperText,
    this.enabled = true,
    this.firstDate,
  });

  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String? label;
  final String? helperText;
  final bool enabled;

  /// Earliest selectable date. Defaults to 10 years ago.
  final DateTime? firstDate;

  @override
  State<DatePickerField> createState() => _DatePickerFieldState();
}

class _DatePickerFieldState extends State<DatePickerField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: DateFormatter.format(widget.value));
  }

  @override
  void didUpdateWidget(DatePickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.text = DateFormatter.format(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial =
        widget.value.isAfter(today) ? today : widget.value;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: widget.firstDate ?? DateTime(now.year - 10),
      lastDate: today,
    );
    if (picked != null) widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: _controller,
      label: widget.label ?? AppStrings.selectDate,
      helperText: widget.helperText,
      suffixIcon: const Padding(
        padding: EdgeInsets.only(right: 4),
        child: Center(
          widthFactor: 1,
          child: Text('📅', style: TextStyle(fontSize: 16)),
        ),
      ),
      readOnly: true,
      enabled: widget.enabled,
      onTap: widget.enabled ? _pick : null,
    );
  }
}
