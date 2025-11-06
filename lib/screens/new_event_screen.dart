import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/constants/expertise.dart';
import 'package:sportsmatch_plus/constants/locations.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/screens/available_courts_screen.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/custom_dropdown.dart';
import 'package:sportsmatch_plus/widgets/number_chip.dart';
import 'package:sportsmatch_plus/widgets/duration_chip.dart';

/// Form to create a new event, optionally proceeding to search courts
/// for reservation after creation.
class NewEventScreen extends StatefulWidget {
  const NewEventScreen({super.key});

  @override
  State<NewEventScreen> createState() => _NewEventScreenState();
}

class _NewEventScreenState extends State<NewEventScreen> {
  String? _selectedSport;
  String? _selectedLevel;
  String? _selectedLocation;
  int _missingPlayers = 1;
  int _selectedDuration = 60;
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _commentsController = TextEditingController();

  bool _isLoading = false; // used to disable buttons during API calls

  void _setLoading(bool value) {
    if (mounted) {
      setState(() => _isLoading = value);
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    _commentsController.dispose();
    super.dispose();
  }

  // -----------------------------
  // Time slots generation
  // -----------------------------
  /// Generates half-hour time slots for the custom picker.
  List<String> _generateTimeSlots() {
    final slots = <String>[];
    for (int hour = 0; hour < 24; hour++) {
      for (int minute in [0, 30]) {
        final hourStr = hour.toString().padLeft(2, '0');
        final minuteStr = minute.toString().padLeft(2, '0');
        slots.add('$hourStr:$minuteStr');
      }
    }
    return slots;
  }

  // -----------------------------
  // Validation
  // -----------------------------
  /// Validates required form fields (sport, level, location, date, time, desc).
  bool _validateForm() {
    if (_selectedSport == null) {
      _showErrorMessage('Por favor selecciona un deporte');
      return false;
    }
    if (_selectedLevel == null) {
      _showErrorMessage('Por favor selecciona un nivel');
      return false;
    }
    if (_selectedLocation == null) {
      _showErrorMessage('Por favor selecciona una ubicación');
      return false;
    }
    if (_dateController.text.isEmpty) {
      _showErrorMessage('Por favor selecciona una fecha');
      return false;
    }
    if (_timeController.text.isEmpty) {
      _showErrorMessage('Por favor selecciona una hora');
      return false;
    }
    if (_commentsController.text.isEmpty) {
      _showErrorMessage('Por favor ingrese una descripcion para el evento');
      return false;
    }
    return true;
  }

  /// Shows a red snackbar with the provided [message].
  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  /// Maps expertise label to backend integer value.
  int _expertiseLabelToValue(String label) {
    switch (label.toLowerCase()) {
      case 'principiante':
        return 0;
      case 'intermedio':
        return 1;
      case 'avanzado':
        return 2;
      case 'profesional':
        return 3;
      default:
        throw Exception('Nivel de experiencia desconocido: $label');
    }
  }

  /// Builds a DateTime from dd/MM/yyyy and HH:mm strings.
  DateTime buildSchedule(String dateStr, String timeStr) {
    // dateStr: "13/10/2025"
    // timeStr: "11:00"

    // separar fecha
    final dateParts = dateStr.split('/');
    final day = int.parse(dateParts[0]);
    final month = int.parse(dateParts[1]);
    final year = int.parse(dateParts[2]);

    // separar hora
    final timeParts = timeStr.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);

    // crear DateTime local
    return DateTime(year, month, day, hour, minute);
  }

  // -----------------------------
  // Event creation
  // -----------------------------
  /// Creates an event without booking a court and shows a success dialog.
  Future<void> _createEventWithoutCourt(BuildContext rootContext) async {
    if (!_validateForm()) return;

    try {
      final sportId = rootContext.read<SportProvider>().sports
          .firstWhere(
            (s) => s.name.toLowerCase() == _selectedSport!.toLowerCase(),
        orElse: () => throw Exception('Deporte no encontrado'),
      )
          .id;

      final user = rootContext.read<UserProvider>().user;
      final selectedLevelInt = _expertiseLabelToValue(_selectedLevel!);

      final schedule = buildSchedule(_dateController.text, _timeController.text);
      // Ajuste requerido por API: restar 3 horas al horario ingresado por el usuario
      final adjustedSchedule = schedule.subtract(const Duration(hours: 3));

      _setLoading(true);

      await rootContext.read<EventProvider>().createEvent({
        'sportId': sportId,
        'expertise': selectedLevelInt,
        'location': _selectedLocation,
        'schedule': adjustedSchedule.toIso8601String(),
        'description': _commentsController.text,
        'duration': _selectedDuration,
        'remaining': _missingPlayers,
      });

      if (!mounted) return;

      _showSuccessDialog(
        rootContext: rootContext,
        title: "Evento creado",
        message: "Tu evento se creó correctamente.",
      );
    } catch (e) {
      // 👇 Captura cualquier excepción (por ejemplo, de red o del backend)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo crear el evento. Intenta nuevamente.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      _setLoading(false);
    }
  }

  /// Creates the event then navigates to AvailableCourtsScreen to pick a court.
  Future<void> _searchCourts() async {
    if (!_validateForm()) return;

    final sportProvider = context.read<SportProvider>();
    final eventProvider = context.read<EventProvider>();

    try {
      // Buscar sportId por nombre
      final sportId = sportProvider.sports
          .firstWhere(
            (s) => s.name.toLowerCase() == _selectedSport!.toLowerCase(),
        orElse: () => throw Exception('Deporte no encontrado'),
      )
          .id;

      // Construir fecha/hora y ajustar huso horario
      final schedule = buildSchedule(_dateController.text, _timeController.text);
      final adjustedSchedule = schedule.subtract(const Duration(hours: 3));

      _setLoading(true);

      // Crear evento en backend
      final createdEventId = await eventProvider.createEvent({
        'sportId': sportId,
        'expertise': _expertiseLabelToValue(_selectedLevel!),
        'location': _selectedLocation,
        'schedule': adjustedSchedule.toIso8601String(),
        'description': _commentsController.text,
        'duration': _selectedDuration,
        'remaining': _missingPlayers,
      });

      _setLoading(false);

      if (createdEventId == null) {
        // Si la API no devolvió un ID, mostrar error
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo crear el evento. Intenta nuevamente.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // ✅ Si el evento se creó, navegar a AvailableCourtsScreen con el ID
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AvailableCourtsScreen(
              eventData: {
                'eventId': createdEventId['eventId'],
                'sport': _selectedSport,
                'level': _selectedLevel,
                'location': _selectedLocation,
                'date': _dateController.text,
                'time': _timeController.text,
                'missingPlayers': _missingPlayers,
                'duration': _selectedDuration,
                'comments': _commentsController.text,
              },
            ),
          ),
        );
      }
    } catch (e) {
      _setLoading(false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ocurrió un error al buscar canchas.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }


  // -----------------------------
  // Dialogs
  // -----------------------------
  /// Dialog shown on successful event creation.
  void _showSuccessDialog({
    required BuildContext rootContext,
    required String title,
    required String message,
  }) {
    showDialog(
      context: rootContext,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success, size: 28),
              const SizedBox(width: 8),
              Text(title),
            ],
          ),
          content: Text(message),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (rootContext.mounted) {
                    rootContext.go('/');
                    //rootContext.goNamed(RouteNames.home);
                  }
                });
              },
              child: const Text("Ir al inicio"),
            ),
          ],
        );
      },
    );
  }

  /// Prompts the user for a custom number of missing players.
  void _pickMissingPlayersNumberDialog() {
    final numberController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('Jugadores faltantes'),
          content: TextField(
            controller: numberController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Número de jugadores',
              hintText: 'Ingresa un número',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final number = int.tryParse(numberController.text);
                if (number != null && number > 0 && number <= 50) {
                  setState(() => _missingPlayers = number);
                  Navigator.of(dialogCtx).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Número inválido (1-50)'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );
  }

  // 🔧 Custom time picker with 30-minute intervals
  /// Custom time picker using the generated 30-minute intervals.
  Future<void> _showTimeSlotPicker() async {
    final timeSlots = _generateTimeSlots();

    final selectedTime = await showDialog<String>(
      context: context,
      builder: (dialogCtx) {
        return Dialog(
          child: Container(
            constraints: const BoxConstraints(maxHeight: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Selecciona una hora',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(dialogCtx).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: timeSlots.length,
                    itemBuilder: (context, index) {
                      final time = timeSlots[index];
                      final isSelected = _timeController.text == time;

                      return ListTile(
                        title: Text(
                          time,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? AppColors.primary : null,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(Icons.check, color: AppColors.primary)
                            : null,
                        selected: isSelected,
                        selectedTileColor: AppColors.primary.withOpacity(0.1),
                        onTap: () => Navigator.of(dialogCtx).pop(time),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selectedTime != null) {
      setState(() {
        _timeController.text = selectedTime;
      });
    }
  }

  // -----------------------------
  // Build
  // -----------------------------
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EventProvider()),
      ],
      child: Scaffold(
        appBar: const CustomAppBar(title: 'Nuevo Evento', showBackButton: true),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Consumer<SportProvider>(
            builder: (context, sportProvider, _) {
              if (sportProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (sportProvider.errorMessage != null) {
                return Center(child: Text(sportProvider.errorMessage!));
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomDropdown(
                          label: 'Deporte',
                          hint: 'Deporte',
                          value: _selectedSport,
                          items: sportProvider.sports.map((s) => s.name).toList(),
                          onChanged: (v) => setState(() => _selectedSport = v),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomDropdown(
                          label: 'Nivel',
                          hint: 'Nivel',
                          value: _selectedLevel,
                          items: Expertise.values.map((e) => e.label).toList(),
                          onChanged: (v) => setState(() => _selectedLevel = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  CustomDropdown(
                    label: 'Lugar',
                    hint: 'Seleccione Lugar',
                    value: _selectedLocation,
                    items: Locations.locations,
                    onChanged: (v) => setState(() => _selectedLocation = v),
                  ),
                  const SizedBox(height: 24),
                  _buildDateAndTimePickers(),
                  const SizedBox(height: 24),
                  _buildMissingPlayersSection(),
                  const SizedBox(height: 24),
                  _buildDurationSection(),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _commentsController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Comentarios (opcional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _createEventWithoutCourt(context),
                          child: const Text('Crear sin cancha'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _searchCourts,
                          child: const Text('Buscar canchas'),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // -----------------------------
  // UI helpers
  // -----------------------------
  Widget _buildDateAndTimePickers() => Row(
    children: [
      Expanded(child: _buildDatePicker()),
      const SizedBox(width: 16),
      Expanded(child: _buildTimePicker()),
    ],
  );

  Widget _buildDatePicker() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Fecha', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      const SizedBox(height: 8),
      TextFormField(
        controller: _dateController,
        readOnly: true,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
            _dateController.text = '${date.day}/${date.month}/${date.year}';
          }
        },
      ),
    ],
  );

  Widget _buildTimePicker() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Hora', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      const SizedBox(height: 8),
      TextFormField(
        controller: _timeController,
        readOnly: true,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          suffixIcon: const Icon(Icons.access_time),
        ),
        onTap: _showTimeSlotPicker, // 🔧 Usar el nuevo picker personalizado
      ),
    ],
  );

  Widget _buildMissingPlayersSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Faltan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var n in [1, 2, 3])
            NumberChip(
              number: n,
              isSelected: _missingPlayers == n,
              onTap: () => setState(() => _missingPlayers = n),
            ),
          _buildPlusChip(),
        ],
      ),
    ],
  );

  Widget _buildPlusChip() => GestureDetector(
    onTap: _pickMissingPlayersNumberDialog,
    child: Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF3F51B5), width: 2),
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Text('+', style: TextStyle(color: Color(0xFF3F51B5), fontSize: 24)),
      ),
    ),
  );

  Widget _buildDurationSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Duración de preferencia (min)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [60, 90, 120]
            .map((d) => DurationChip(
          duration: d,
          isSelected: _selectedDuration == d,
          onTap: () => setState(() => _selectedDuration = d),
        ))
            .toList(),
      ),
    ],
  );
}
