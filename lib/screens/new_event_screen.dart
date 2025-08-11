import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/custom_dropdown.dart';
import 'package:sportsmatch_plus/screens/available_courts_screen.dart';
import 'package:sportsmatch_plus/models/event.dart';

import '../theme/app_colors.dart';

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

  final List<String> _sports = ['Fútbol', 'Básquet', 'Tenis', 'Vóley'];
  final List<String> _levels = ['Principiante', 'Intermedio', 'Avanzado'];
  final List<String> _locations = ['Buenos Aires', 'Córdoba', 'Rosario'];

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
    _dateController.text = '20/6/2025';
    _timeController.text = '1:16';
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

  Future<void> _createEventWithoutCourt() async {
    if (!_validateForm()) return;

    final event = Event(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sport: _selectedSport!,
      level: _selectedLevel!,
      location: _selectedLocation!,
      date: _dateController.text,
      time: _timeController.text,
      missingPlayers: _missingPlayers,
      duration: _selectedDuration,
      comments: _commentsController.text,
      creatorName: 'Fran Ferr', // Nombre del usuario actual
      hasCourt: false,
      createdAt: DateTime.now(),
    );

    _setLoading(true);
    await context.read<EventProvider>().createEvent(event);
    _setLoading(false);

    _showSuccessDialog(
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
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: AppColors.success,
                size: 28,
              ),
              const SizedBox(width: 8),
              Text(title),
            ],
          ),
          content: Text(message),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cerrar diálogo
                // Navegar al home y limpiar toda la pila
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                      (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
              ),
              child: const Text('Ir al Inicio'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EventProvider(),
      child: Scaffold(
        appBar: const CustomAppBar(
          title: 'Nuevo Evento',
          showBackButton: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomDropdown(
                      label: 'Deporte',
                      hint: 'Deporte', // Texto más corto
                      value: _selectedSport,
                      items: _sports,
                      onChanged: (value) {
                        setState(() {
                          _selectedSport = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomDropdown(
                      label: 'Nivel',
                      hint: 'Nivel', // Texto más corto
                      value: _selectedLevel,
                      items: _levels,
                      onChanged: (value) {
                        setState(() {
                          _selectedLevel = value;
                        });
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
                items: _locations,
                onChanged: (value) {
                  setState(() {
                    _selectedLocation = value;
                  });
                },
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fecha',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _dateController,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            suffixIcon: const Icon(Icons.calendar_today),
                          ),
                          readOnly: true,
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
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hora',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _timeController,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            suffixIcon: const Icon(Icons.access_time),
                          ),
                          readOnly: true,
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
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                'Faltan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNumberChip(1),
                  _buildNumberChip(2),
                  _buildNumberChip(3),
                  _buildPlusChip(),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                'Duración de preferencia (min)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildDurationChip(60),
                  _buildDurationChip(90),
                  _buildDurationChip(120),
                ],
              ),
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
                      onPressed: _createEventWithoutCourt,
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
          ),
        ),
      )
    );
  }

  Widget _buildNumberChip(int number) {
    final isSelected = _missingPlayers == number;
    return GestureDetector(
      onTap: () {
        setState(() {
          _missingPlayers = number;
        });
      },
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

  Widget _buildPlusChip() {
    return GestureDetector(
      onTap: () {
        _showCustomNumberDialog();
      },
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color(0xFF3F51B5),
            width: 2,
          ),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Text(
            '+',
            style: TextStyle(
              color: Color(0xFF3F51B5),
              fontWeight: FontWeight.w500,
              fontSize: 24,
            ),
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
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final number = int.tryParse(numberController.text);
                if (number != null && number > 0 && number <= 50) {
                  setState(() {
                    _missingPlayers = number;
                  });
                  Navigator.of(context).pop();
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

  Widget _buildDurationChip(int duration) {
    final isSelected = _selectedDuration == duration;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDuration = duration;
        });
      },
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