import 'package:flutter/material.dart';

/// Constrains its child to take the full available width.
class FullWidth extends StatelessWidget {
  final Widget widget;

  const FullWidth(this.widget, {super.key});

  /// Wraps [widget] in a [SizedBox] with `double.infinity` width.
  @override
  Widget build(BuildContext context) {
    return SizedBox(width: double.infinity, child: widget);
  }
}
