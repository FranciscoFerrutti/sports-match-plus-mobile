import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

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
      final event = Event(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sport: widget.eventData!['sport'],
        level: widget.eventData!['level'],
        location: widget.eventData!['location'],
        date: widget.eventData!['date'],
        time: widget.eventData!['time'],
        missingPlayers: widget.eventData!['missingPlayers'],
        duration: widget.eventData!['duration'],
        comments: widget.eventData!['comments'] ?? '',
        creatorName: 'Fran Ferr',
        hasCourt: true,
        courtName: courtName,
        courtPrice: price,
        createdAt: DateTime.now(),
      );

      _setLoading(true);
      _eventProvider.createEvent(event);
      _setLoading(false);
      //_eventService.createEvent(event); FIXME
    }

    showDialog(
      context: context,
      barrierDismissible: false, // No permitir cerrar tocando fuera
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
                // Cerrar el diálogo primero
                Navigator.of(context).pop();

                // Navegar al home y limpiar TODA la pila de navegación
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/', // Ruta del home
                      (route) => false, // Eliminar todas las rutas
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
  void initState() {
    super.initState();
    // Aquí podrías cargar datos iniciales si es necesario
    // Por ejemplo, cargar las canchas disponibles desde un servicio
    // _eventProvider.loadAvailableCourts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Buscar Canchas',
        showBackButton: true,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: AppColors.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Canchas disponibles',
                  style: TextStyle(
                    color: AppColors.textOnPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.eventData?['date'] ?? '8/3/2025'} | ${widget.eventData?['time'] ?? '12:30'} hs | ${widget.eventData?['duration'] ?? '90'} min',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildCourtCard(
                  'Megation',
                  'cancha Futbol 11',
                  '11 jugadores',
                  '\$1000',
                  '90 MIN',
                  '${widget.eventData?['date'] ?? '8/3/2025'} - ${widget.eventData?['time'] ?? '12:30'} hs',
                  'Puerto Madero',
                ),
                _buildCourtCard(
                  'Club Atlético',
                  'cancha Futbol 7',
                  '7 jugadores',
                  '\$800',
                  '60 MIN',
                  '${widget.eventData?['date'] ?? '8/3/2025'} - 14:00 hs',
                  'Palermo',
                ),
                _buildCourtCard(
                  'Deportivo Central',
                  'cancha Futbol 11',
                  '11 jugadores',
                  '\$1200',
                  '120 MIN',
                  '${widget.eventData?['date'] ?? '8/3/2025'} - 16:30 hs',
                  'Belgrano',
                ),
              ],
            ),
          ),
        ],
      ),
      // Removemos la bottom navigation de esta pantalla
      // bottomNavigationBar: AppBottomNavigation(
      //   currentIndex: _currentIndex,
      //   onTap: _onBottomNavTap,
      // ),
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
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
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
                      color: AppColors.successLight.withValues(alpha: 0.2),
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