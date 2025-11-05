import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/models/reservation.dart';
import 'package:sportsmatch_plus/models/sport.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';
import 'package:sportsmatch_plus/constants/reservation_status.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/providers/payment_provider.dart';
import 'package:sportsmatch_plus/providers/reservation_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class EventDetailScreen extends StatelessWidget {
  final String eventId;

  const EventDetailScreen({
    super.key,
    required this.eventId,
  });

  @override
  Widget build(BuildContext context) {
    // 🔧 Create the EventProvider locally for this screen
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => EventProvider()..loadEvent(eventId),
        ),
        ChangeNotifierProvider(
          create: (_) => ReservationProvider()..loadReservationsByEvent(eventId),
        ),
        ChangeNotifierProvider(create: (_) => PaymentProvider())
      ],
      child: _EventDetailScreenContent(eventId: eventId),
    );
  }
}

class _EventDetailScreenContent extends StatefulWidget {
  final String eventId;

  const _EventDetailScreenContent({
    required this.eventId,
  });

  @override
  State<_EventDetailScreenContent> createState() => _EventDetailScreenContentState();
}

class _EventDetailScreenContentState extends State<_EventDetailScreenContent> {
  @override
  void initState() {
    super.initState();
    // Load sports and user data if not already loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadGlobalData();
    });
  }

  Future<void> _loadGlobalData() async {
    try {
      final sportProv = context.read<SportProvider>();
      final userProv = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();

      // Only load if not already loaded
      if (sportProv.sports.isEmpty) {
        await sportProv.loadSports();
      }

      if (userProv.user == null && authProvider.userId != 0) {
        await userProv.loadUser(authProvider.userId.toString());
      }
    } catch (e) {
      print('Error loading global data: $e');
    }
  }

  Future<void> _onRefresh() async {
    final eventProv = context.read<EventProvider>();
    final resProv = context.read<ReservationProvider>();

    await Future.wait([
      eventProv.loadEvent(widget.eventId),
      resProv.loadReservationsByEvent(widget.eventId),
    ]);
  }

  void _navigateToReservationDetail(BuildContext context, Reservation reservation) {
    // Create a mock Field and CourtAvailability from reservation data
    if (reservation.field != null && reservation.timeSlots != null && reservation.timeSlots!.isNotEmpty) {
      final reservedField = reservation.field!;
      final reservedTimeSlot = reservation.timeSlots!.first;
      
      // Create Field object from ReservedField
      final field = Field(
        id: int.parse(reservedField.clubId),
        name: reservedField.name,
        description: reservedField.description,
        cost: reservation.cost ?? 0.0,
        capacity: 10, // Default capacity since it's not in ReservedField
        clubId: int.parse(reservedField.clubId),
        sports: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        slotDuration: 60, // Default duration
      );
      
      // Create CourtAvailability object from ReservedTimeSlot
      final courtAvailability = CourtAvailability(
        id: int.parse(reservedTimeSlot.id),
        fieldId: int.parse(reservation.fieldId),
        reservationId: reservation.id,
        availabilityDate: reservedTimeSlot.date,
        startTime: reservedTimeSlot.startTime,
        endTime: reservedTimeSlot.endTime,
        slotStatus: 'reserved',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );
      
      context.goNamed(
        RouteNames.reservationDetail,
        extra: {
          'field': field,
          'selectedSlot': courtAvailability,
          'eventData': null,
          'isViewOnly': true, // Flag to indicate this is view-only mode
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo cargar la información de la reserva')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer4<EventProvider, ReservationProvider, SportProvider, UserProvider>(
      builder: (context, eventProv, resProv, sportProv, userProv, _) {
        // Show loading only if event is loading
        if (eventProv.isLoading && eventProv.event == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Show error if event failed to load
        if (eventProv.errorMessage != null && eventProv.event == null) {
          return Scaffold(
            appBar: const CustomAppBar(title: "Evento", showBackButton: true),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    eventProv.errorMessage ?? 'Error cargando evento',
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _onRefresh,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        final Event? event = eventProv.event;
        if (event == null) {
          return const Scaffold(
            body: Center(child: Text('Evento no encontrado')),
          );
        }

        final List<Reservation> reservations = resProv.reservations;
        
        // Filter out cancelled reservations
        final List<Reservation> activeReservations = reservations
            .where((reservation) => reservation.status != ReservationStatus.cancelled)
            .toList();
        final List<Sport> sports = sportProv.sports;
        final User? currUser = userProv.user;

        // Resolve sport name from provider
        final String sportName = sports.isNotEmpty
            ? sports
            .firstWhere(
              (s) => s.id.toString() == event.sportId.toString(),
          orElse: () => Sport(id: 0, name: "Deporte desconocido"),
        )
            .name
            : "Cargando...";

        return Scaffold(
          backgroundColor: Colors.grey[100],
          appBar: const CustomAppBar(title: "Evento", showBackButton: true),
          body: RefreshIndicator(
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _EventHeader(event: event, sportName: sportName),
                    const SizedBox(height: 16),
                    _ReservationSection(
                      reservations: activeReservations,
                      onViewDetail: (reservation) => _navigateToReservationDetail(context, reservation),
                      event: event,
                      currUser: currUser,
                    ),
                    const SizedBox(height: 16),
                    _ActionSection(
                      event: event,
                      currUser: currUser,
                      reservations: activeReservations,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EventHeader extends StatelessWidget {
  final Event event;
  final String sportName;

  const _EventHeader({required this.event, required this.sportName});

  Widget buildAvatar(Event event, BuildContext rootContext) {
    if (event.organizerType != OrganizerType.USER) {
      return const Icon(Icons.person, size: 30, color: Colors.grey);
    }

    final user = event.userOwner!;
    final futureImage = rootContext.read<UserProvider>().fetchUserImage(user.id);

    return FutureBuilder<String?>(
      future: futureImage,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          );
        }

        final base64Image = snapshot.data;
        if (base64Image != null && base64Image.isNotEmpty) {
          try {
            final bytes = base64Decode(base64Image);
            return ClipOval(
              child: Image.memory(
                bytes,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                const Icon(Icons.person, size: 30, color: Colors.grey),
              ),
            );
          } catch (_) {}
        }

        return const Icon(Icons.person, size: 30, color: Colors.grey);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile section with name and rating - CENTERED
            Column(
              children: [
                // Profile picture placeholder
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: buildAvatar(event, context),
                ),
                const SizedBox(height: 16),
                Text(
                  event.organizerType == OrganizerType.USER 
                    ? ('${event.userOwner?.firstName ?? ''} ${event.userOwner?.lastName ?? ''}'.trim().isEmpty ? 'Usuario' : '${event.userOwner?.firstName ?? ''} ${event.userOwner?.lastName ?? ''}'.trim())
                    : (event.clubOwner?.name ?? 'Club'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.star,
                      size: 16,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '0.0/5 | 0 partidos', //todo user rating/ api call user/id/rating
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  sportName,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _InfoRow(icon: Icons.calendar_today, label: 'Fecha', value: event.formattedDate),
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.trending_up, label: 'Nivel', value: 'Avanzado'),
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.location_on, label: 'Ubicación', value: event.location),
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.description, label: 'Descripción', value: event.description.isNotEmpty ? event.description : 'Sin descripción'),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}


class _ReservationSection extends StatelessWidget {
  final List<Reservation> reservations;
  final Function(Reservation) onViewDetail;
  final Event event;
  final User? currUser;

  const _ReservationSection({
    required this.reservations,
    required this.onViewDetail,
    required this.event,
    required this.currUser,
  });

  @override
  Widget build(BuildContext context) {
    // Check if current user is the event owner
    final bool isOwner = currUser != null && 
        ((event.organizerType == OrganizerType.USER && currUser!.id == event.userOwner?.id) ||
         (event.organizerType == OrganizerType.CLUB && currUser!.id.toString() == event.clubOwner?.id.toString()));

    if (reservations.isEmpty) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: Text(
              "No hay reservas de cancha aún",
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      );
    }

    final reservation = reservations.first; // Assuming one reservation per event
    final statusText = _getStatusText(reservation.status);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Reserva:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    statusText,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            // Only show reservation buttons if user is the owner
            if (isOwner) ...[
              const SizedBox(height: 16),
              _ReservationButtons(
                reservation: reservation,
                onViewDetail: onViewDetail,
                eventId: event.id.toString(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getStatusText(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.pending:
        return "Esperando confirmación de club";
      case ReservationStatus.confirmed:
        return "Ya podes hacer el pago.";
      case ReservationStatus.cancelled:
        return "Esta reserva fue cancelada";
      case ReservationStatus.completed:
        return "Reserva completada";
      case ReservationStatus.unknown:
        return "Estado desconocido";
    }
  }
}

class _ReservationButtons extends StatelessWidget {
  final Reservation reservation;
  final Function(Reservation) onViewDetail;
  final String eventId;

  const _ReservationButtons({
    required this.reservation,
    required this.onViewDetail,
    required this.eventId,
  });

  @override
  Widget build(BuildContext context) {
    Future<void> _cancelReservation(BuildContext ctx) async {
      final resProvider = ctx.read<ReservationProvider>();
      final success = await resProvider.cancelReservation(
        eventId: eventId,
        reservationId: reservation.id.toString(),
      );

      if (!ctx.mounted) return; // ✅ evita error si el widget se desmontó

      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Reserva cancelada correctamente'
                : 'Error al cancelar la reserva',
          ),
        ),
      );
    }

    switch (reservation.status) {
      case ReservationStatus.pending:
        return Column(
          children: [
            _ActionButton(
              text: "Ver detalle de reserva",
              color: AppColors.primary,
              onPressed: () => onViewDetail(reservation),
            ),
            const SizedBox(height: 8),
            _ActionButton(
              text: "Cancelar reserva",
              color: Colors.orange,
              onPressedAsync: () => _cancelReservation(context),
            ),
          ],
        );

      case ReservationStatus.confirmed:
        return Column(
          children: [
            _ActionButton(
              text: "Ver detalle de reserva",
              color: AppColors.primary,
              onPressed: () => onViewDetail(reservation),
            ),
            const SizedBox(height: 8),
            _ActionButton(
              text: "Pagar reserva",
              color: AppColors.success,
              onPressed: () {
                context.read<PaymentProvider>()
                  .createPayment(reservation.id)
                  .then((uri) => uri != null ? 
                    launchUrl(uri) : 
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Error creando pago')),
                    )
                  );
              },
            ),
            const SizedBox(height: 8),
            _ActionButton(
              text: "Cancelar reserva",
              color: Colors.orange,
              onPressedAsync: () => _cancelReservation(context),
            ),
          ],
        );

      case ReservationStatus.cancelled:
        return _ActionButton(
          text: "Esta reserva fue cancelada",
          color: Colors.grey,
          onPressed: null,
        );

      case ReservationStatus.completed:
        return _ActionButton(
          text: "Reserva completada",
          color: AppColors.success,
          onPressed: null,
        );

      case ReservationStatus.unknown:
        return _ActionButton(
          text: "Estado desconocido",
          color: Colors.grey,
          onPressed: null,
        );
    }
  }
}


class _ActionButton extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback? onPressed;
  final Future<void> Function()? onPressedAsync;

  const _ActionButton({
    required this.text,
    required this.color,
    this.onPressed,
    this.onPressedAsync,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressedAsync != null
            ? () async {
          try {
            await onPressedAsync!();
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error inesperado: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        }
            : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor:
          (onPressed != null || onPressedAsync != null) ? Colors.white : Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ActionSection extends StatelessWidget {
  final Event event;
  final User? currUser;
  final List<Reservation> reservations;

  const _ActionSection({
    required this.event,
    required this.currUser,
    required this.reservations,
  });

  @override
  Widget build(BuildContext context) {
    if (currUser == null) {
      return const SizedBox.shrink();
    }

    final bool isOwner = currUser?.id ==
        (event.organizerType == OrganizerType.USER
            ? event.userOwner?.id
            : event.clubOwner?.id.toString());
    final bool hasReservation = reservations.isNotEmpty;

    // Only show "Buscar Canchas" button if user is owner and has no reservations
    if (isOwner && !hasReservation) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            final eventData = {
              'sport': event.sportId.toString(),
              'date': event.formattedDate,
              'time': event.formattedTime,
              'duration': event.duration,
              'missingPlayers': event.remaining,
              'location': event.location,
              'eventId': event.id.toString(),
            };
            context.goNamed(
              RouteNames.availableCourts,
              extra: eventData,
            );
          },
          icon: const Icon(Icons.search),
          label: const Text(
            "Buscar Canchas",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    if (!isOwner) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            // TODO: join event
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Funcionalidad próximamente')),
            );
          },
          icon: const Icon(Icons.person_add),
          label: const Text(
            "Anotarme al Evento",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}