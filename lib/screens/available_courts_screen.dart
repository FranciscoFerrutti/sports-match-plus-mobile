import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/providers/fields_provider.dart';

class AvailableCourtsScreen extends StatefulWidget {
  final Map<String, dynamic>? eventData;

  const AvailableCourtsScreen({
    super.key,
    this.eventData,
  });

  @override
  State<AvailableCourtsScreen> createState() => _AvailableCourtsScreenState();
}

class _AvailableCourtsScreenState extends State<AvailableCourtsScreen> {
  final EventProvider _eventProvider = EventProvider();
  bool _isLoading = false;

  void _setLoading(bool value) {
    if (mounted) {
      setState(() {
        _isLoading = value;
      });
    }
  }

  void _bookCourt(String courtName, String price) {
    if (widget.eventData != null) {

      _setLoading(true);
      //_eventProvider.createEvent(
      //  {
      //
      //  }
      //);
      _setLoading(false);
    }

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
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Canchas Disponibles',
        showBackButton: true,
      ),
      body: MultiProvider(
        providers: [
          ChangeNotifierProvider<FieldsProvider>(
            create: (_) => FieldsProvider(),
          ),
        ],
        child: Consumer<FieldsProvider>(
          builder: (context, provider, _) {
            if (!provider.isLoading &&
                !provider.hasLoaded &&
                provider.errorMessage == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {

                provider.loadAvailableFields(
                  date: widget.eventData?['date'] ?? '',
                  time: widget.eventData?['time'] ?? '',
                  location: widget.eventData?['location'],
                  sport: widget.eventData?['sport'],
                );
              });
            }

            // Loading state
            if (provider.isLoading) {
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

            // Error state
            if (provider.errorMessage != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error al cargar canchas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        provider.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        provider.clearFields(); // 🔑 Limpiar estado antes de recargar
                        provider.loadAvailableFields(
                          date: widget.eventData?['date'] ?? '',
                          time: widget.eventData?['time'] ?? '',
                          location: widget.eventData?['location'],
                          sport: widget.eventData?['sport'],
                        );
                      },
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              );
            }

            // Empty state - 🔑 SOLO mostrar si ya cargó y no hay resultados
            if (provider.hasLoaded && provider.availableFields.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.sports_tennis,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No hay canchas disponibles',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Intenta con otra fecha u horario',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        provider.clearFields(); // 🔑 Limpiar estado antes de recargar
                        provider.loadAvailableFields(
                          date: widget.eventData?['date'] ?? '',
                          time: widget.eventData?['time'] ?? '',
                          location: widget.eventData?['location'],
                          sport: widget.eventData?['sport'],
                        );
                      },
                      child: const Text('Buscar de nuevo'),
                    ),
                  ],
                ),
              );
            }

            // Success state - Show the list of available fields
            return Padding(
              padding: const EdgeInsets.all(16),
              child: ListView.builder(
                itemCount: provider.availableFields.length,
                itemBuilder: (context, index) {
                  final Field field = provider.availableFields[index];

                  final String clubDisplayName;
                  if (field.club != null) {
                    if (field.club!.name.isNotEmpty) {
                      clubDisplayName = field.club!.name;
                    } else if (field.club!.location != null &&
                        field.club!.location!.locality.isNotEmpty) {
                      clubDisplayName = field.club!.location!.locality;
                    } else {
                      clubDisplayName = 'Club sin nombre';
                    }
                  } else {
                    clubDisplayName = 'Club desconocido';
                  }

                  return _buildCourtCard(
                    field.name,
                    field.sportsOrEmpty.isNotEmpty
                        ? field.sportsOrEmpty.first.name
                        : 'Deporte',
                    field.capacity.toString(),
                    '\$${field.costPerSlot}',
                    '${widget.eventData?['duration'] ?? '90'} MIN',
                    '${widget.eventData?['date'] ?? ''} - ${widget.eventData?['time'] ?? ''} hs',
                    clubDisplayName,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCourtCard(
      String name,
      String type,
      String capacity,
      String price,
      String duration,
      String dateTime,
      String location,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      type,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Capacidad: $capacity',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      duration,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    price,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateTime,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight,
                ),
              ),
              Text(
                location,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _bookCourt(name, price),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Reservar Cancha'),
            ),
          ),
        ],
      ),
    );
  }
}