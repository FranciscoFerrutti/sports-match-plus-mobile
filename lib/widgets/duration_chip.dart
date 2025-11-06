import 'package:flutter/material.dart';

/// Selectable chip showing a duration value in minutes.
class DurationChip extends StatelessWidget {
  final int duration;
  final bool isSelected;
  final VoidCallback onTap;

  const DurationChip({
    super.key,
    required this.duration,
    required this.isSelected,
    required this.onTap,
  });

  /// Builds a pill-shaped chip that toggles selection via [onTap].
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3F51B5) : Colors.transparent,
          border: Border.all(
            color: const Color(0xFF3F51B5),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          duration.toString(),
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF3F51B5),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
