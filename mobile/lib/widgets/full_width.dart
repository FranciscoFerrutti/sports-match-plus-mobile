import 'package:flutter/material.dart';

class FullWidth extends StatelessWidget {
  final Widget widget;

  const FullWidth(this.widget, {super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: double.infinity, child: widget);
  }
}
