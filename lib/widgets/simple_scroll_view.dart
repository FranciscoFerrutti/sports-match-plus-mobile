import 'package:flutter/material.dart';

/// SingleChildScrollView wrapper that expands its child to full viewport height
/// when content is short, avoiding undersized pages.
class SimpleScrollView extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const SimpleScrollView({super.key, required this.child, this.padding});

  /// Builds a scroll view with a constrained, intrinsic-height child.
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
