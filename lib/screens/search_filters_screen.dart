import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:sportsmatch_plus/constants/expertise.dart';
import 'package:sportsmatch_plus/constants/locations.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/bottom_navigation.dart';
import 'package:sportsmatch_plus/widgets/custom_dropdown.dart';
import 'package:sportsmatch_plus/providers/filter_provider.dart';

/// Screen to select and persist search filters for events listing.
class SearchFiltersScreen extends StatefulWidget {
  const SearchFiltersScreen({super.key});

  @override
  State<SearchFiltersScreen> createState() => _SearchFiltersScreenState();
}

class _SearchFiltersScreenState extends State<SearchFiltersScreen> {
  int _currentIndex = 0;

  String? selectedLocation;
  String? selectedLevel;
  String selectedTimeSlot = '';
  bool showOnlyClubs = false;
  final TextEditingController dateController = TextEditingController();

  final List<String> availableLocations = Locations.locations;
  final List<String> availableLevels = Expertise.values.map((e) => e.label).toList();

  @override
  void initState() {
    super.initState();
    // Cargar los filtros seleccionados del provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final filters = Provider.of<FilterProvider>(context, listen: false).selectedFilters;
      setState(() {
        selectedLocation = filters['location'];
        selectedLevel = filters['level'];
        selectedTimeSlot = filters['timeSlot'] ?? '';
        showOnlyClubs = filters['showOnlyClubs'] ?? false;
        dateController.text = filters['date'] ?? '';
      });
    });
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  /// Saves selected filters to [FilterProvider] and navigates to Home.
  void _onSaveFilters() {
    // Guardar los filtros en el provider
    Provider.of<FilterProvider>(context, listen: false).updateFilters(
      location: selectedLocation,
      level: selectedLevel,
      date: dateController.text,
      timeSlot: selectedTimeSlot,
      showOnlyClubs: showOnlyClubs,
    );
    context.goNamed(RouteNames.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Filtros de búsqueda',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LocationDropdown(
              locations: availableLocations,
              selected: selectedLocation,
              onChanged: (value) => setState(() => selectedLocation = value),
            ),
            const SizedBox(height: 24),

            LevelDropdown(
              levels: availableLevels,
              selected: selectedLevel,
              onChanged: (value) => setState(() => selectedLevel = value),
            ),
            const SizedBox(height: 24),

            DatePickerField(
              controller: dateController,
              label: "Fecha:",
            ),
            const SizedBox(height: 24),

            TimeSlotSelector(
              selected: selectedTimeSlot,
              onChanged: (value) => setState(() => selectedTimeSlot = value),
            ),
            const SizedBox(height: 32),

            ClubSwitch(
              value: showOnlyClubs,
              onChanged: (value) => setState(() => showOnlyClubs = value),
            ),
            const SizedBox(height: 48),

            SaveButton(onPressed: _onSaveFilters),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTap,
      ),
    );
  }
}

//
// --- Reusable Widgets ---
//

class LocationDropdown extends StatelessWidget {
  final List<String> locations;
  final String? selected;
  final ValueChanged<String?> onChanged;

  const LocationDropdown({
    super.key,
    required this.locations,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CustomDropdown(
      label: 'Ubicación:',
      hint: 'Seleccione ubicación',
      value: selected,
      items: locations,
      onChanged: onChanged,
    );
  }
}

class LevelDropdown extends StatelessWidget {
  final List<String> levels;
  final String? selected;
  final ValueChanged<String?> onChanged;

  const LevelDropdown({
    super.key,
    required this.levels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CustomDropdown(
      label: 'Nivel de juego:',
      hint: 'Seleccione nivel',
      value: selected,
      items: levels,
      onChanged: onChanged,
    );
  }
}

class DatePickerField extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const DatePickerField({
    super.key,
    required this.controller,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: true,
          decoration: InputDecoration(
            hintText: 'Elija una fecha',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            suffixIcon: const Icon(Icons.calendar_today),
          ),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) {
              controller.text = '${date.day}/${date.month}/${date.year}';
            }
          },
        ),
      ],
    );
  }
}

class TimeSlotSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const TimeSlotSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final options = ['Mañana', 'Tarde', 'Noche'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Horario:',
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: options.map((option) {
            final isSelected = selected == option;
            return GestureDetector(
              onTap: () => onChanged(isSelected ? '' : option),
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF3F51B5) : Colors.transparent,
                  border: Border.all(color: const Color(0xFF3F51B5), width: 2),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF3F51B5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class ClubSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const ClubSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Mostrar sólo clubes:',
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFF3F51B5),
        ),
      ],
    );
  }
}

class SaveButton extends StatelessWidget {
  final VoidCallback onPressed;

  const SaveButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3F51B5),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text(
          'Guardar',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
