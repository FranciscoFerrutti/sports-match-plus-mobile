import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';
import 'package:sportsmatch_plus/providers/reservation_provider.dart';
import 'package:sportsmatch_plus/services/field_service.dart';
import 'package:sportsmatch_plus/providers/fields_provider.dart';
import 'package:sportsmatch_plus/widgets/court_card.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:go_router/go_router.dart';

/// Lists available courts for given event criteria and lets the user book one.
class AvailableCourtsScreen extends StatefulWidget {
  final Map<String, dynamic>? eventData;

  const AvailableCourtsScreen({super.key, this.eventData});

  @override
  State<AvailableCourtsScreen> createState() => _AvailableCourtsScreenState();
}

class _AvailableCourtsScreenState extends State<AvailableCourtsScreen> {
  bool _isBooking = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Buscar Canchas',
        showBackButton: true,
      ),
      body: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FieldsProvider()),
          ChangeNotifierProvider(create: (_) => ReservationProvider()),
        ],
        child: Consumer2<FieldsProvider, ReservationProvider>(
          builder: (context, fieldsProvider, reservationProvider, _) {
            _initializeProvider(fieldsProvider);

            if (fieldsProvider.isLoading) return const _LoadingState();

            if (fieldsProvider.errorMessage != null) {
              return _ErrorState(
                message: fieldsProvider.errorMessage!,
                onRetry: () => _retryLoad(fieldsProvider),
              );
            }

            if (fieldsProvider.hasLoaded && fieldsProvider.availableFields.isEmpty) {
              return _EmptyState(onRetry: () => _retryLoad(fieldsProvider));
            }

            return Stack(
              children: [
                _SuccessState(
                  fields: fieldsProvider.availableFields,
                  eventData: widget.eventData,
                  onBook: _bookCourt,
                ),
                if (_isBooking)
                  Container(
                    color: Colors.black.withOpacity(0.3),
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Triggers initial load of available fields when not already loaded.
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

  /// Clears and retries loading available fields.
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

  /// Creates a reservation for the selected slot using [ReservationProvider].
  Future<void> _bookCourt(
      BuildContext ctx,
      Field field,
      String courtName,
      String price,
      CourtAvailability? selectedSlot,
      ) async {
    if (widget.eventData == null || selectedSlot == null) return;

    final reservationProvider = ctx.read<ReservationProvider>();
    final rawEventId = widget.eventData?['eventId'];

    // Normalización segura del eventId
    final int eventId = switch (rawEventId) {
      int id => id,
      String idStr => int.tryParse(idStr) ?? 0,
      _ => 0,
    };

    if (eventId == 0) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(
          content: Text('Error: evento no válido'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isBooking = true);

    try {
      final success = await reservationProvider.createReservation(
        eventId: eventId,
        fieldId: field.id,
        slotIds: [selectedSlot.id],
      );

      if (!mounted) return;
      setState(() => _isBooking = false);

      if (success) {
        _showSuccessDialog(ctx);
      } else {
        ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(
            content: Text('No se pudo crear la reserva. Intenta nuevamente.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => _isBooking = false);
      if (mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          const SnackBar(
            content: Text('Ocurrió un error al crear la reserva.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }


  void _showSuccessDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.success, size: 28),
              const SizedBox(width: 8),
              const Text('Reserva solicitada'),
            ],
          ),
          content: const Text(
            'Tu reserva fue solicitada correctamente. Te notificaremos cuando sea confirmada.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (ctx.mounted) ctx.go('/');
                });
              },
              child: const Text('Ir al inicio'),
            ),
          ],
        );
      },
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
            child: Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600])),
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
  final Future<void> Function(
      BuildContext ctx,
      Field field,
      String name,
      String price,
      CourtAvailability? selectedSlot,
      ) onBook;

  const _SuccessState({
    required this.fields,
    required this.eventData,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header with date, time and duration
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: Colors.grey[50],
          child: Column(
            children: [
              const Text(
                'Canchas disponibles',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${eventData?['date'] ?? 'N/A'} | ${eventData?['time'] ?? 'N/A'} | ${eventData?['duration'] ?? 'N/A'} min',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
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
          ),
        ),
      ],
    );
  }
}

class _FieldCardWithSlots extends StatefulWidget {
  final Field field;
  final Map<String, dynamic>? eventData;
  final Future<void> Function(
      BuildContext ctx,
      Field field,
      String name,
      String price,
      CourtAvailability? selectedSlot,
      ) onBook;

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

      if (!mounted) return;

      setState(() {
        _availableSlots = slots.where((s) => s.isAvailable).toList();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _availableSlots = []);
    }
  }


  @override
  Widget build(BuildContext context) {
    if (_availableSlots.isEmpty) return const SizedBox.shrink();

    return Column(
      children: _availableSlots.map((slot) {
        return CourtCard(
          field: widget.field,
          availableSlot: slot,
          eventData: widget.eventData,
          onBook: (ctx, field, name, price, selectedSlot) =>
              widget.onBook(ctx, field, name, price, selectedSlot),
        );
      }).toList(),
    );
  }
}
