import 'package:flutter/material.dart';

/// Circular number chip that can be selected and tapped.
class NumberChip extends StatelessWidget {
  final int number;
  final bool isSelected;
  final VoidCallback onTap;

  const NumberChip({
    super.key,
    required this.number,
    required this.isSelected,
    required this.onTap,
  });

  /// Builds a circular chip with number text inside.
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3F51B5) : Colors.transparent,
          border: Border.all(
            color: const Color(0xFF3F51B5),
            width: 2,
          ),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            number.toString(),
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF3F51B5),
              fontWeight: FontWeight.w500,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }
}
