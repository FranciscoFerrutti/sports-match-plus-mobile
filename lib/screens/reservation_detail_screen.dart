import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';
import 'package:sportsmatch_plus/providers/club_provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

class ReservationDetailScreen extends StatelessWidget {
  final Field field;
  final CourtAvailability selectedSlot;
  final Map<String, dynamic>? eventData;
  final bool isViewOnly;

  const ReservationDetailScreen({
    super.key,
    required this.field,
    required this.selectedSlot,
    this.eventData,
    this.isViewOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ClubProvider()..loadClubById(field.clubId),
      child: _ReservationDetailContent(
        field: field,
        selectedSlot: selectedSlot,
        eventData: eventData,
        isViewOnly: isViewOnly,
      ),
    );
  }
}

class _ReservationDetailContent extends StatelessWidget {
  final Field field;
  final CourtAvailability selectedSlot;
  final Map<String, dynamic>? eventData;
  final bool isViewOnly;

  const _ReservationDetailContent({
    required this.field,
    required this.selectedSlot,
    this.eventData,
    this.isViewOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ClubProvider>(
      builder: (context, clubProvider, _) {
        final clubAddress = clubProvider.club?.location?.address ?? 'Dirección no disponible';
        final clubName = clubProvider.club?.name ?? 'Club desconocido';
        final price = '\$${field.cost}';
        
        // Calculate duration from start and end time
        final start = DateTime.parse('2025-01-01 ${selectedSlot.startTime}');
        final end = DateTime.parse('2025-01-01 ${selectedSlot.endTime}');
        final duration = end.difference(start).inMinutes;

        return Scaffold(
      appBar: const CustomAppBar(
        title: 'Reserva Cancha',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // Header section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Nueva Reserva',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Estás solicitando una reserva para',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  clubName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          
          // Reservation details card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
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
                        _DetailRow('Lugar:', clubName),
                        _DetailRow('Ubicación', clubAddress),
                        _DetailRow('Cancha:', field.name),
                        _DetailRow('Fecha:', selectedSlot.availabilityDate),
                        _DetailRow('Hora:', '${selectedSlot.startTime.substring(0, 5)} hs'),
                        _DetailRow('Duración:', '$duration min'),
                        _DetailRow('Capacidad:', '${field.capacity} jugadores'),
                        _DetailRow('Descripción:', field.description ?? 'Sin descripción'),
                        const SizedBox(height: 8),
                        _DetailRow('Costo:', price, isCost: true),
                      ],
                    ),
                  ),
                  
                  // Only show action button if not in view-only mode
                  if (!isViewOnly) ...[
                    const SizedBox(height: 24),
                    
                    // Action button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _requestReservation(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.textOnPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Solicitar reserva',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
      },
    );
  }

  Widget _DetailRow(String label, String value, {bool isCost = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: isCost ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isCost ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _requestReservation(BuildContext context) {
    // Show loading or success dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success, size: 28),
            SizedBox(width: 8),
            Text('¡Reserva Solicitada!'),
          ],
        ),
        content: const Text(
          'Tu solicitud de reserva ha sido enviada exitosamente. '
          'Recibirás una confirmación pronto.',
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
}
