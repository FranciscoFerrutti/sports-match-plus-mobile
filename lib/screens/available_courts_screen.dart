import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';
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


  Future<void> _bookCourt(BuildContext ctx, Field field, String courtName, String price, CourtAvailability? selectedSlot) async {
    if (widget.eventData == null || selectedSlot == null) {
      return;
    }

    // Navigate to reservation detail screen
    ctx.goNamed(
      RouteNames.reservationDetail,
      extra: {
        'field': field,
        'selectedSlot': selectedSlot,
        'eventData': widget.eventData,
      },
    );
  }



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
        // List of available courts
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
    if (_availableSlots.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: _availableSlots.map((slot) {
        return CourtCard(
          field: widget.field,
          availableSlot: slot,
          eventData: widget.eventData,
          onBook: (ctx, field, name, price, selectedSlot) => widget.onBook(ctx, field, name, price, selectedSlot),
        );
      }).toList(),
    );
  }
}