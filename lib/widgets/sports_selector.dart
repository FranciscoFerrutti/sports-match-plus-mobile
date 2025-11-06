import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/models/sport.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

/// Chip-based multi-select for available [Sport] items from [SportProvider].
class SportsSelector extends StatelessWidget {
  final List<Sport> selectedSports;
  final ValueChanged<List<Sport>> onSelectionChanged;

  const SportsSelector({
    super.key,
    required this.selectedSports,
    required this.onSelectionChanged,
  });

  /// Renders a label and a list of [ChoiceChip]s with toggle behavior.
  @override
  Widget build(BuildContext context) {
    final availableSports = context.watch<SportProvider>().sports;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Deportes',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: availableSports.map((sport) {
            final isSelected = selectedSports.contains(sport);
            return ChoiceChip(
              label: Text(sport.name),
              selected: isSelected,
              selectedColor: AppColors.primary..withOpacity(0.2),
              onSelected: (_) {
                final updated = List<Sport>.from(selectedSports);
                isSelected ? updated.remove(sport) : updated.add(sport);
                onSelectionChanged(updated);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
