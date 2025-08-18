import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/constants/expertise.dart';
import 'package:sportsmatch_plus/constants/locations.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/models/sport.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/providers/location_list_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/screens/available_courts_screen.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/custom_dropdown.dart';
import 'package:sportsmatch_plus/widgets/number_chip.dart';
import 'package:sportsmatch_plus/widgets/duration_chip.dart';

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

  bool _isLoading = false;

  void _setLoading(bool value) {
    if (mounted) {
      setState(() {
        _isLoading = value;
      });
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    _commentsController.dispose();
    super.dispose();
  }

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
    return true;
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _createEventWithoutCourt(BuildContext ctx) async {
    if (!_validateForm()) return;

    int sportId = ctx.read<SportProvider>().sports
        .firstWhere(
          (sport) => sport.name.toLowerCase() == _selectedSport!.toLowerCase(),
          orElse: () => throw Exception('Deporte no encontrado'),
        )
        .id;

    final event = Event(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sport: sportId.toString(),
      level: _selectedLevel!,
      location: _selectedLocation!,
      date: _dateController.text,
      time: _timeController.text,
      missingPlayers: _missingPlayers,
      duration: _selectedDuration,
      comments: _commentsController.text,
      creatorName: 'Fran Ferr',
      hasCourt: false,
      createdAt: DateTime.now(),
    );

    _setLoading(true);
    await ctx.read<EventProvider>().createEvent(event);
    _setLoading(false);

    if (!mounted) return; // <--- evita usar context si el widget se desmontó

    _showSuccessDialog(
      rootContext: ctx, // <--- pasa el contexto "bueno" (de la pantalla)
      title: '¡Evento Creado!',
      message: 'Tu evento de $_selectedSport ha sido creado exitosamente.',
    );

  }

  void _searchCourts() {
    if (!_validateForm()) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AvailableCourtsScreen(
          eventData: {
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

  void _showSuccessDialog({
    required BuildContext rootContext,
    required String title,
    required String message,
  }) {
    // Capturamos el router desde el rootContext (no el del diálogo)
    final router = GoRouter.of(rootContext);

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
                // 1) Cerrar el diálogo (con GoRouter)
                dialogCtx.pop();

                // 2) Navegar a home en el próximo frame (ya sin el modal)
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  router.goNamed(RouteNames.home);
                });
              },
              child: const Text('Ir al Inicio'),
            ),
          ],
        );
      },
    );
  }




  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => SportProvider()..loadSports()),
        ChangeNotifierProvider(create: (_) => LocationListProvider()..loadLocations()),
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
                          items: sportProvider.sports.map((sport) => sport.name).toList(),
                          onChanged: (value) {
                            setState(() => _selectedSport = value);
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomDropdown(
                          label: 'Nivel',
                          hint: 'Nivel',
                          value: _selectedLevel,
                          items: Expertise.values.map((e) => e.label).toList(),
                          onChanged: (value) {
                            setState(() => _selectedLevel = value);
                          },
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
                    onChanged: (value) {
                      setState(() => _selectedLocation = value);
                    },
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
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3F51B5),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Crear sin cancha'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _searchCourts,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3F51B5),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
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

  Widget _buildDateAndTimePickers() {
    return Row(
      children: [
        Expanded(
          child: _buildDatePicker(),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildTimePicker(),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Column(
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
  }

  Widget _buildTimePicker() {
    return Column(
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
          onTap: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
            );
            if (time != null) {
              _timeController.text = '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
            }
          },
        ),
      ],
    );
  }

  Widget _buildMissingPlayersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Faltan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            NumberChip(
              number: 1,
              isSelected: _missingPlayers == 1,
              onTap: () => setState(() => _missingPlayers = 1),
            ),
            NumberChip(
              number: 2,
              isSelected: _missingPlayers == 2,
              onTap: () => setState(() => _missingPlayers = 2),
            ),
            NumberChip(
              number: 3,
              isSelected: _missingPlayers == 3,
              onTap: () => setState(() => _missingPlayers = 3),
            ),
            _buildPlusChip(),
          ],
        ),
      ],
    );
  }

  Widget _buildPlusChip() {
    return GestureDetector(
      onTap: _showCustomNumberDialog,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF3F51B5), width: 2),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Text(
            '+',
            style: TextStyle(color: Color(0xFF3F51B5), fontWeight: FontWeight.w500, fontSize: 24),
          ),
        ),
      ),
    );
  }

  void _showCustomNumberDialog() {
    final TextEditingController numberController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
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
              onPressed: () => context.goNamed(RouteNames.home),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final number = int.tryParse(numberController.text);
                if (number != null && number > 0 && number <= 50) {
                  setState(() => _missingPlayers = number);
                  context.goNamed(RouteNames.home);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Por favor ingresa un número válido (1-50)'),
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

  Widget _buildDurationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Duración de preferencia (min)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            DurationChip(
              duration: 60,
              isSelected: _selectedDuration == 60,
              onTap: () => setState(() => _selectedDuration = 60),
            ),
            DurationChip(
              duration: 90,
              isSelected: _selectedDuration == 90,
              onTap: () => setState(() => _selectedDuration = 90),
            ),
            DurationChip(
              duration: 120,
              isSelected: _selectedDuration == 120,
              onTap: () => setState(() => _selectedDuration = 120),
            ),
          ],
        ),
      ],
    );
  }
}
