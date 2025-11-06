import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:sportsmatch_plus/constants/locations.dart';

/// Multi-select chip list for choosing one or more locations.
class LocationSelector extends StatelessWidget {
  final List<String> selectedLocations;
  final ValueChanged<List<String>> onSelectionChanged;

  const LocationSelector({
    super.key,
    required this.selectedLocations,
    required this.onSelectionChanged,
  });

  /// Renders a labeled list of [FilterChip]s from configured locations.
  @override
  Widget build(BuildContext context) {
    final availableLocations = Locations.locations;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ubicaciones',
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
          children: availableLocations.map((location) {
            final isSelected = selectedLocations.contains(location);
            return FilterChip(
              label: Text(location),
              selected: isSelected,
              selectedColor: AppColors.primary.withOpacity(0.2),
              onSelected: (_) {
                final updated = List<String>.from(selectedLocations);
                isSelected ? updated.remove(location) : updated.add(location);
                onSelectionChanged(updated);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
