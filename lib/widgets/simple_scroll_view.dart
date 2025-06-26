import 'package:flutter/material.dart';

class SimpleScrollView extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const SimpleScrollView({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(child: child),
        ),
      ),
    );
  }
}
