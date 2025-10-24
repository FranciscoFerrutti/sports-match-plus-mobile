import 'package:flutter/material.dart';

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

  String? _validator(String? _) {
    return widget.validator?.call(_date);
  }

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
