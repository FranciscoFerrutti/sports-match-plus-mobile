import 'package:flutter/material.dart';

/// Vertically stretches a form to full height with body and actions areas.
class FullHeightForm extends StatelessWidget {
  final Key formKey;
  final Widget body;
  final Widget actions;
  final double spacing;

  const FullHeightForm({
    super.key,
    required this.formKey,
    required this.body,
    required this.actions,
    this.spacing = 0.0,
  });

  /// Builds a [Form] with a spaced [Column] containing [body] and [actions].
  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: spacing,
        children: [body, actions],
      ),
    );
  }
}
