import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';
import 'package:sportsmatch_plus/providers/club_provider.dart';
import 'package:sportsmatch_plus/providers/reservation_provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

/// Displays details for a selected court reservation and allows requesting it
/// unless opened in view-only mode.
class ReservationDetailScreen extends StatefulWidget {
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
  State<ReservationDetailScreen> createState() => _ReservationDetailScreenState();
}

class _ReservationDetailScreenState extends State<ReservationDetailScreen> {
  bool _isRequesting = false;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ClubProvider()..loadClubById(widget.field.clubId)),
        ChangeNotifierProvider(create: (_) => ReservationProvider()),
      ],
      child: Consumer<ClubProvider>(
        builder: (context, clubProvider, _) {
          final clubAddress =
              clubProvider.club?.location?.address ?? 'Dirección no disponible';
          final clubName = clubProvider.club?.name ?? 'Club desconocido';
          final price = '\$${widget.field.cost}';

          final start = DateTime.parse('2025-01-01 ${widget.selectedSlot.startTime}');
          final end = DateTime.parse('2025-01-01 ${widget.selectedSlot.endTime}');
          final duration = end.difference(start).inMinutes;

          return Scaffold(
            appBar: const CustomAppBar(
              title: 'Reserva Cancha',
              showBackButton: true,
            ),
            body: Stack(
              children: [
                Column(
                  children: [
                    // Header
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

                    // Body
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildDetailsCard(
                              clubName: clubName,
                              clubAddress: clubAddress,
                              price: price,
                              duration: duration,
                            ),
                            if (!widget.isViewOnly) ...[
                              const SizedBox(height: 24),
                              _buildActionButton(context),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Loading overlay
                if (_isRequesting)
                  Container(
                    color: Colors.black.withOpacity(0.3),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Card showing club, field and timeslot details and cost.
  Widget _buildDetailsCard({
    required String clubName,
    required String clubAddress,
    required String price,
    required int duration,
  }) {
    return Container(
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
          _DetailRow('Ubicación:', clubAddress),
          _DetailRow('Cancha:', widget.field.name),
          _DetailRow('Fecha:', widget.selectedSlot.availabilityDate),
          _DetailRow('Hora:', '${widget.selectedSlot.startTime.substring(0, 5)} hs'),
          _DetailRow('Duración:', '$duration min'),
          _DetailRow('Capacidad:', '${widget.field.capacity} jugadores'),
          _DetailRow('Descripción:', widget.field.description ?? 'Sin descripción'),
          const SizedBox(height: 8),
          _DetailRow('Costo:', price, isCost: true),
        ],
      ),
    );
  }

  /// Primary action button to request the reservation.
  Widget _buildActionButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isRequesting ? null : () => _requestReservation(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text(
          'Solicitar reserva',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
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
              style: const TextStyle(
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

  /// Calls [ReservationProvider.createReservation] and shows feedback.
  Future<void> _requestReservation(BuildContext context) async {
    final reservationProvider = context.read<ReservationProvider>();
    final eventId = widget.eventData?['eventId'];

    if (eventId == null) {
      _showSnackBar(context, 'Error: el evento no es válido.');
      return;
    }

    setState(() => _isRequesting = true);

    try {
      final success = await reservationProvider.createReservation(
        eventId: eventId,
        fieldId: widget.field.id,
        slotIds: [widget.selectedSlot.id],
      );

      if (!mounted) return;
      setState(() => _isRequesting = false);

      if (success) {
        _showSuccessDialog(context);
      } else {
        _showSnackBar(context, 'No se pudo crear la reserva. Intenta nuevamente.');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRequesting = false);
      _showSnackBar(context, 'Ocurrió un error inesperado.');
    }
  }

  /// Convenience snackbar helper for error messages.
  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  /// Success dialog offering to return to Home.
  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success, size: 28),
            SizedBox(width: 8),
            Text('¡Reserva solicitada!'),
          ],
        ),
        content: const Text(
          'Tu solicitud fue enviada correctamente. Recibirás una confirmación pronto.',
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
            child: const Text('Ir al inicio'),
          ),
        ],
      ),
    );
  }
}
