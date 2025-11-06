import 'package:flutter/material.dart';

/// Text form field that opens a date picker and stores the selected date.
///
/// Displays dd/mm/yyyy, returns the picked value via [onChanged] and supports
/// custom [validator] that receives the selected [DateTime].
class DateFormField extends StatefulWidget {
  final DateTime firstDate;
  final DateTime lastDate;
  final String? labelText;
  final void Function(DateTime? value)? onChanged;
  final String? Function(DateTime? value)? validator;

  const DateFormField({
    super.key,
    required this.firstDate,
    required this.lastDate,
    this.labelText,
    this.onChanged,
    this.validator,
  });

  @override
  State<StatefulWidget> createState() => _DateFormFieldState();
}

class _DateFormFieldState extends State<DateFormField> {
  final _controller = TextEditingController();

  DateTime? _date;

  /// Opens a date picker constrained by [firstDate]/[lastDate] and updates
  /// the text field plus invokes [onChanged].
  void _onTap() async {
    final date = await showDatePicker(
      context: context,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
    );

    if (date == null) {
      return;
    }

    _controller.text = '${date.day}/${date.month}/${date.year}';
    _date = date;

    widget.onChanged?.call(date);
  }

  /// Delegates validation to the widget-level [validator] using the picked date.
  String? _validator(String? _) {
    return widget.validator?.call(_date);
  }

  /// Builds a read-only [TextFormField] with a calendar suffix icon.
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      decoration: InputDecoration(
        suffixIcon: const Icon(Icons.calendar_today),
        labelText: widget.labelText,
        hintText: 'dd/mm/yyyy',
      ),
      readOnly: true,
      onTap: _onTap,
      validator: _validator,
    );
  }
}
