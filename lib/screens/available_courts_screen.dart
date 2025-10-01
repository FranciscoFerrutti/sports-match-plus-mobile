import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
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
  final EventProvider _eventProvider = EventProvider();
  bool _isLoading = false;

  void _setLoading(bool value) {
    if (mounted) setState(() => _isLoading = value);
  }

  void _bookCourt(String courtName, String price) {
    if (widget.eventData != null) {
      _setLoading(true);
      // TODO: implementar createEvent en EventProvider
      _setLoading(false);
    }

    _showReservationDialog(courtName, price);
  }

  void _showReservationDialog(String courtName, String price) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.success, size: 28),
            const SizedBox(width: 8),
            const Text('¡Cancha Reservada!'),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            'Has reservado exitosamente:\n\n'
                '• Cancha: $courtName\n'
                '• Precio: $price\n'
                '• Deporte: ${widget.eventData?['sport'] ?? 'N/A'}\n'
                '• Fecha: ${widget.eventData?['date'] ?? 'N/A'}\n'
                '• Hora: ${widget.eventData?['time'] ?? 'N/A'}\n'
                '• Duración: ${widget.eventData?['duration'] ?? 'N/A'} min\n'
                '• Faltan: ${widget.eventData?['missingPlayers'] ?? 'N/A'} jugadores',
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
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
      body: ChangeNotifierProvider(
        create: (_) => FieldsProvider(),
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
  final void Function(String name, String price) onBook;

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
          return CourtCard(
            field: field,
            eventData: eventData,
            onBook: onBook,
          );
        },
      ),
    );
  }
}