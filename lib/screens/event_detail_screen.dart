import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

enum ReservationStatus {
  waitingConfirmation,
  readyToPay,
  confirmed,
  cancelled,
}

class EventDetailScreen extends StatefulWidget {
  //final Event event;
  final String? eventId;

  const EventDetailScreen({
    super.key,
    required this.eventId,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  ReservationStatus _reservationStatus = ReservationStatus.waitingConfirmation;

  String get _reservationStatusText {
    return '';
    /*
    switch (_reservationStatus) {
      case ReservationStatus.waitingConfirmation:
        return widget.event.hasCourt
            ? 'Esperando confirmación de club'
            : 'Buscando cancha disponible';
      case ReservationStatus.readyToPay:
        return 'Ya podés hacer el pago.';
      case ReservationStatus.confirmed:
        return 'Reserva confirmada';
      case ReservationStatus.cancelled:
        return 'Reserva cancelada';
    }
    */
  }

  void _showReservationDetails(Event event) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detalle de Reserva',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Estado:', _reservationStatusText),
            if (event.hasCourt && event.courtName != null)
              _buildDetailRow('Cancha:', event.courtName!),
            if (event.courtPrice != null)
              _buildDetailRow('Precio:', event.courtPrice!),
            _buildDetailRow('Ubicación:', event.location),
            _buildDetailRow('Fecha:', event.date),
            _buildDetailRow('Hora:', event.time),
            _buildDetailRow('Duración:', '${event.duration} minutos'),
            _buildDetailRow('Jugadores faltantes:', '${event.missingPlayers}'),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Cerrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _payReservation() {
    setState(() {
      _reservationStatus = ReservationStatus.confirmed;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('¡Pago realizado con éxito! Reserva confirmada.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _cancelReservation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar Reserva'),
        content: const Text('¿Estás seguro que querés cancelar esta reserva?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _reservationStatus = ReservationStatus.cancelled;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Reserva cancelada'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );
  }

  void _simulateStatusChange(Event event) {
    // Simular cambio de estado después de 3 segundos
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _reservationStatus == ReservationStatus.waitingConfirmation) {
        setState(() {
          _reservationStatus = ReservationStatus.readyToPay;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(event.hasCourt
                ? '¡El club confirmó la cancha! Ya podés pagar.'
                : '¡Encontramos cancha disponible! Ya podés pagar.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<EventProvider>(context, listen: false);
      provider.loadEvent(widget.eventId ?? '').then((_) {
        // Simulate status change after loading event
      });
    });

    //_simulateStatusChange();
  }

  @override
  Widget build(BuildContext context) {
    final event = context.watch<EventProvider>().event!;
    return ChangeNotifierProvider(
      create: (_) => EventProvider()..loadEvent(widget.eventId ?? ''), // TODO: check this is ok
      child: Consumer<EventProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            backgroundColor: Colors.grey[100],
            appBar: const CustomAppBar(
              title: 'Evento',
              showBackButton: true,
            ),
            body: SingleChildScrollView(
              child: Column(
                children: [
                  // User Profile Section
                  Container(
                    width: double.infinity,
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.grey[400],
                          child: Icon(
                            Icons.person,
                            size: 30,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.creatorName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Row(
                                children: [
                                  Icon(Icons.star, color: Colors.amber, size: 16),
                                  SizedBox(width: 4),
                                  Text(
                                    '0.0',
                                    style: TextStyle(fontSize: 14, color: Colors.grey),
                                  ),
                                  Text(
                                    ' / 5 ',
                                    style: TextStyle(fontSize: 14, color: Colors.grey),
                                  ),
                                  Text(
                                    '0 partidos',
                                    style: TextStyle(fontSize: 14, color: Colors.grey),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                event.sport,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Event Details Section
                  Container(
                    width: double.infinity,
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _buildEventDetailRow('Fecha:', '${event.date} ${event.time}'),
                        _buildEventDetailRow('Nivel:', event.level),
                        _buildEventDetailRow('Ubicación:', event.location),
                        _buildEventDetailRow('Duración:', '${event.duration} minutos'),
                        _buildEventDetailRow('Jugadores faltantes:', '${event.missingPlayers}'),
                        if (event.hasCourt && event.courtName != null)
                          _buildEventDetailRow('Cancha:', event.courtName!),
                        if (event.courtPrice != null)
                          _buildEventDetailRow('Precio:', event.courtPrice!),
                        _buildEventDetailRow(
                          'Descripción:',
                          event.comments.isNotEmpty
                              ? event.comments
                              : 'Somos un grupo de amigos que queremos jugar un partido',
                          isDescription: true,
                        ),
                        _buildEventDetailRow('Reserva:', _reservationStatusText, isReservation: true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        // Ver detalle de reserva button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _showReservationDetails(event),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Ver detalle de reserva',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Conditional action button
                        if (_reservationStatus == ReservationStatus.readyToPay)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _payReservation,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.success,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Pagar reserva',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),

                        if (_reservationStatus != ReservationStatus.cancelled)
                          const SizedBox(height: 12),

                        // Cancel button
                        if (_reservationStatus != ReservationStatus.cancelled)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _cancelReservation,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Cancelar reserva',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );

  }

  Widget _buildEventDetailRow(String label, String value, {bool isDescription = false, bool isReservation = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: isReservation
                    ? (_reservationStatus == ReservationStatus.readyToPay
                    ? AppColors.success
                    : AppColors.textSecondary)
                    : AppColors.textSecondary,
                fontWeight: isReservation ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}