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

class EventDetailScreen extends StatelessWidget {
  final String? eventId;

  const EventDetailScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EventProvider()..loadEvent(eventId ?? ''),
      child: const _EventDetailView(),
    );
  }
}

class _EventDetailView extends StatefulWidget {
  const _EventDetailView();

  @override
  State<_EventDetailView> createState() => _EventDetailViewState();
}

class _EventDetailViewState extends State<_EventDetailView> {
  ReservationStatus _reservationStatus = ReservationStatus.waitingConfirmation;

  // --- RESERVATION STATUS MAPPER ---
  String _mapReservationStatusText(Event event) {
    switch (_reservationStatus) {
      case ReservationStatus.waitingConfirmation:
        return event.hasCourt
            ? 'Esperando confirmación de club'
            : 'Buscando cancha disponible';
      case ReservationStatus.readyToPay:
        return 'Ya podés hacer el pago.';
      case ReservationStatus.confirmed:
        return 'Reserva confirmada';
      case ReservationStatus.cancelled:
        return 'Reserva cancelada';
    }
  }

  // --- RESERVATION ACTIONS ---
  void _payReservation(BuildContext context) {
    setState(() => _reservationStatus = ReservationStatus.confirmed);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('¡Pago realizado con éxito! Reserva confirmada.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _cancelReservation(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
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
              setState(() => _reservationStatus = ReservationStatus.cancelled);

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

  void _showReservationDetails(BuildContext context, Event event) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _ReservationDetailsSheet(
        event: event,
        statusText: _mapReservationStatusText(event),
      ),
    );
  }

  // --- SIMULATE STATUS CHANGE ---
  void _simulateStatusChange(Event event) {
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      if (_reservationStatus == ReservationStatus.waitingConfirmation) {
        setState(() => _reservationStatus = ReservationStatus.readyToPay);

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
    // _simulateStatusChange se puede llamar luego de cargar el evento
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EventProvider>(
      builder: (context, provider, _) {
        final event = provider.event;
        if (event == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: Colors.grey[100],
          appBar: const CustomAppBar(
            title: 'Evento',
            showBackButton: true,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                _EventCreatorSection(event: event),
                const SizedBox(height: 8),
                _EventDetailsSection(
                  event: event,
                  reservationStatus: _reservationStatus,
                  reservationStatusText: _mapReservationStatusText(event),
                ),
                const SizedBox(height: 24),
                _EventActions(
                  event: event,
                  reservationStatus: _reservationStatus,
                  onShowDetails: () => _showReservationDetails(context, event),
                  onPay: () => _payReservation(context),
                  onCancel: () => _cancelReservation(context),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- SUBWIDGETS ---

class _EventCreatorSection extends StatelessWidget {
  final Event event;
  const _EventCreatorSection({required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey[400],
            child: Icon(Icons.person, size: 30, color: Colors.grey[600]),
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
                    Text('0.0 / 5 | 0 partidos',
                        style: TextStyle(fontSize: 14, color: Colors.grey)),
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
    );
  }
}

class _EventDetailsSection extends StatelessWidget {
  final Event event;
  final ReservationStatus reservationStatus;
  final String reservationStatusText;

  const _EventDetailsSection({
    required this.event,
    required this.reservationStatus,
    required this.reservationStatusText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _DetailRow(label: 'Fecha:', value: '${event.date} ${event.time}'),
          _DetailRow(label: 'Nivel:', value: event.level),
          _DetailRow(label: 'Ubicación:', value: event.location),
          _DetailRow(label: 'Duración:', value: '${event.duration} minutos'),
          _DetailRow(label: 'Jugadores faltantes:', value: '${event.missingPlayers}'),
          if (event.hasCourt && event.courtName != null)
            _DetailRow(label: 'Cancha:', value: event.courtName!),
          if (event.courtPrice != null)
            _DetailRow(label: 'Precio:', value: event.courtPrice!),
          _DetailRow(
            label: 'Descripción:',
            value: event.comments.isNotEmpty
                ? event.comments
                : 'Somos un grupo de amigos que queremos jugar un partido',
          ),
          _DetailRow(
            label: 'Reserva:',
            value: reservationStatusText,
            isReservation: true,
            status: reservationStatus,
          ),
        ],
      ),
    );
  }
}

class _EventActions extends StatelessWidget {
  final Event event;
  final ReservationStatus reservationStatus;
  final VoidCallback onShowDetails;
  final VoidCallback onPay;
  final VoidCallback onCancel;

  const _EventActions({
    required this.event,
    required this.reservationStatus,
    required this.onShowDetails,
    required this.onPay,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Ver detalle
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onShowDetails,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Ver detalle de reserva'),
            ),
          ),
          const SizedBox(height: 12),
          // Pagar
          if (reservationStatus == ReservationStatus.readyToPay)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onPay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Pagar reserva'),
              ),
            ),
          if (reservationStatus != ReservationStatus.cancelled)
            const SizedBox(height: 12),
          // Cancelar
          if (reservationStatus != ReservationStatus.cancelled)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onCancel,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Cancelar reserva'),
              ),
            ),
        ],
      ),
    );
  }
}

// --- SMALLER WIDGETS ---
class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isReservation;
  final ReservationStatus? status;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isReservation = false,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    final color = isReservation && status == ReservationStatus.readyToPay
        ? AppColors.success
        : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: isReservation ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReservationDetailsSheet extends StatelessWidget {
  final Event event;
  final String statusText;

  const _ReservationDetailsSheet({
    required this.event,
    required this.statusText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Detalle de Reserva',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary)),
          const SizedBox(height: 16),
          _DetailRow(label: 'Estado:', value: statusText),
          if (event.hasCourt && event.courtName != null)
            _DetailRow(label: 'Cancha:', value: event.courtName!),
          if (event.courtPrice != null)
            _DetailRow(label: 'Precio:', value: event.courtPrice!),
          _DetailRow(label: 'Ubicación:', value: event.location),
          _DetailRow(label: 'Fecha:', value: event.date),
          _DetailRow(label: 'Hora:', value: event.time),
          _DetailRow(label: 'Duración:', value: '${event.duration} minutos'),
          _DetailRow(
              label: 'Jugadores faltantes:', value: '${event.missingPlayers}'),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white),
              child: const Text('Cerrar'),
            ),
          ),
        ],
      ),
    );
  }
}
