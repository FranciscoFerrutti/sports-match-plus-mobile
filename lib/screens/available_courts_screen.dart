import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/providers/reservation_provider.dart';
import 'package:sportsmatch_plus/services/field_service.dart';
import 'package:sportsmatch_plus/providers/fields_provider.dart';
import 'package:sportsmatch_plus/widgets/court_card.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

class AvailableCourtsScreen extends StatefulWidget {
  final Map<String, dynamic>? eventData;

  const AvailableCourtsScreen({super.key, this.eventData});

  @override
  State<AvailableCourtsScreen> createState() => _AvailableCourtsScreenState();
}

class _AvailableCourtsScreenState extends State<AvailableCourtsScreen> {

  void _setLoading(bool value) {}

  Future<void> _bookCourt(BuildContext ctx, Field field, String courtName, String price, CourtAvailability? selectedSlot) async {
    if (widget.eventData == null || selectedSlot == null) {
      _showReservationDialog(courtName, price, success: false, message: 'Por favor selecciona un horario disponible.');
      return;
    }

    _setLoading(true);
    try {
      final eventId = int.parse(widget.eventData!['eventId']);
      final eventDate = widget.eventData!['date'];
      final eventDuration = widget.eventData!['duration'] as int;

      // Update the event with the new time slot
      final newSchedule = _buildNewSchedule(eventDate, selectedSlot.startTime);
      
      final eventUpdateSuccess = await ctx.read<EventProvider>().updateEvent(
        eventId: eventId,
        schedule: newSchedule,
        duration: eventDuration,
      );

      if (!eventUpdateSuccess) {
        _showReservationDialog(courtName, price, success: false, message: 'Error actualizando el evento.');
        return;
      }

      // Create the reservation with the selected slot
      final reservationSuccess = await ctx.read<ReservationProvider>().createReservation(
        eventId: eventId,
        fieldId: field.id,
        slotIds: [selectedSlot.id],
      );

      _showReservationDialog(courtName, price, success: reservationSuccess);
    } catch (e) {
      print(e);
      _showReservationDialog(courtName, price, success: false);
    } finally {
      _setLoading(false);
    }
  }

  String _buildNewSchedule(String date, String time) {
    // Parse the time and apply -3 hours offset
    final timeParts = time.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);
    
    // Create DateTime with the time and subtract 3 hours
    final schedule = DateTime(2025, 1, 1, hour, minute); // Use dummy date
    final adjustedSchedule = schedule.subtract(const Duration(hours: 3));
    
    // Return only the time in HH:MM format
    return '${adjustedSchedule.hour.toString().padLeft(2, '0')}:'
           '${adjustedSchedule.minute.toString().padLeft(2, '0')}';
  }

  void _showReservationDialog(String courtName, String price, {required bool success, String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            Icon(success ? Icons.check_circle : Icons.error, color: success ? AppColors.success : Colors.red, size: 28),
            const SizedBox(width: 8),
            Text(success ? '¡Cancha Reservada!' : 'No se pudo reservar'),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            success 
              ? 'Has reservado exitosamente:\n\n'
                  '• Cancha: $courtName\n'
                  '• Precio: $price\n'
                  '• Deporte: ${widget.eventData?['sport'] ?? 'N/A'}\n'
                  '• Fecha: ${widget.eventData?['date'] ?? 'N/A'}\n'
                  '• Hora: ${widget.eventData?['time'] ?? 'N/A'}\n'
                  '• Duración: ${widget.eventData?['duration'] ?? 'N/A'} min\n'
                  '• Faltan: ${widget.eventData?['missingPlayers'] ?? 'N/A'} jugadores'
              : (message ?? 'Error al reservar $courtName. Por favor, inténtalo de nuevo.'),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.goNamed(RouteNames.home);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
            ),
            child: const Text('Ir al Inicio'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Canchas Disponibles',
        showBackButton: true,
      ),
      body: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FieldsProvider()),
          ChangeNotifierProvider(create: (_) => ReservationProvider()),
        ],
        child: Consumer<FieldsProvider>(
          builder: (context, provider, _) {
            _initializeProvider(provider);

            if (provider.isLoading) return const _LoadingState();
            if (provider.errorMessage != null) {
              return _ErrorState(
                message: provider.errorMessage!,
                onRetry: () => _retryLoad(provider),
              );
            }
            if (provider.hasLoaded && provider.availableFields.isEmpty) {
              return _EmptyState(onRetry: () => _retryLoad(provider));
            }

            return _SuccessState(
              fields: provider.availableFields,
              eventData: widget.eventData,
              onBook: _bookCourt,
            );
          },
        ),
      ),
    );
  }

  void _initializeProvider(FieldsProvider provider) {
    if (!provider.isLoading && !provider.hasLoaded && provider.errorMessage == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        provider.loadAvailableFields(
          date: widget.eventData?['date'] ?? '',
          time: widget.eventData?['time'] ?? '',
          durationMinutes: int.tryParse('${widget.eventData?['duration']}'),
          location: widget.eventData?['location'],
          sport: widget.eventData?['sport'],
        );
      });
    }
  }

  void _retryLoad(FieldsProvider provider) {
    provider.clearFields();
    provider.loadAvailableFields(
      date: widget.eventData?['date'] ?? '',
      time: widget.eventData?['time'] ?? '',
      durationMinutes: int.tryParse('${widget.eventData?['duration']}'),
      location: widget.eventData?['location'],
      sport: widget.eventData?['sport'],
    );
  }
}

/// -------------------- STATES --------------------

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Buscando canchas disponibles...'),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text(
            'Error al cargar canchas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onRetry;

  const _EmptyState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.sports_tennis, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('No hay canchas disponibles',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Intenta con otra fecha u horario',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: const Text('Buscar de nuevo')),
        ],
      ),
    );
  }
}

class _SuccessState extends StatelessWidget {
  final List<Field> fields;
  final Map<String, dynamic>? eventData;
  final Future<void> Function(BuildContext ctx, Field field, String name, String price, CourtAvailability? selectedSlot) onBook;

  const _SuccessState({
    required this.fields,
    required this.eventData,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView.builder(
        itemCount: fields.length,
        itemBuilder: (context, index) {
          final field = fields[index];
          return _FieldCardWithSlots(
            field: field,
            eventData: eventData,
            onBook: onBook,
          );
        },
      ),
    );
  }
}

class _FieldCardWithSlots extends StatefulWidget {
  final Field field;
  final Map<String, dynamic>? eventData;
  final Future<void> Function(BuildContext ctx, Field field, String name, String price, CourtAvailability? selectedSlot) onBook;

  const _FieldCardWithSlots({
    required this.field,
    required this.eventData,
    required this.onBook,
  });

  @override
  State<_FieldCardWithSlots> createState() => _FieldCardWithSlotsState();
}

class _FieldCardWithSlotsState extends State<_FieldCardWithSlots> {
  List<CourtAvailability> _availableSlots = [];

  @override
  void initState() {
    super.initState();
    _loadAvailableSlots();
  }

  Future<void> _loadAvailableSlots() async {
    if (widget.eventData?['date'] == null) return;
    
    try {
      final slots = await FieldService().fetchAvailabilityForField(
        fieldId: widget.field.id,
        date: widget.eventData!['date'],
      );
      setState(() {
        _availableSlots = slots.where((s) => s.isAvailable).toList();
      });
    } catch (e) {
      setState(() => _availableSlots = []);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CourtCard(
      field: widget.field,
      availableSlots: _availableSlots,
      onBook: (ctx, field, name, price, selectedSlot) => widget.onBook(ctx, field, name, price, selectedSlot),
    );
  }
}