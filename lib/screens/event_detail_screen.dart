import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/models/reservation.dart';
import 'package:sportsmatch_plus/models/sport.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:sportsmatch_plus/models/participant.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';
import 'package:sportsmatch_plus/constants/reservation_status.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';
import 'package:sportsmatch_plus/constants/user_status.dart';
import 'package:sportsmatch_plus/constants/expertise.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/providers/reservation_provider.dart';
import 'package:sportsmatch_plus/providers/participant_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';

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
        ChangeNotifierProvider(
          create: (_) => ParticipantProvider(),
        ),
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
  bool _actionLoading = false; // Local loading state for join/quit actions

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
      // Participants will be loaded automatically when event is available (in build method)
    } catch (e) {
      print('Error loading global data: $e');
    }
  }

  Future<void> _handleJoinEvent() async {
    if (mounted && !_actionLoading) {
      setState(() {
        _actionLoading = true;
      });

      try {
        final participantProv = context.read<ParticipantProvider>();
        final currUser = context.read<UserProvider>().user;
        
        if (currUser == null) return;

        final success = await participantProv.joinEvent(
          widget.eventId,
          currUser.id.toString(),
        );

        // Optimistic: if success, mark user as REQUESTING immediately
        if (success) {
          participantProv.upsertLocalParticipant(
            eventId: widget.eventId,
            userId: currUser.id.toString(),
            status: false, // requesting/pending
            firstname: currUser.firstName,
            lastname: currUser.lastName,
            imageUrl: currUser.profileImageUrl,
          );
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Solicitud enviada correctamente'
                  : participantProv.errorMessage ?? 'Error al anotarse al evento',
            ),
            backgroundColor: success ? AppColors.success : Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _actionLoading = false;
          });
        }
      }
    }
  }

  Future<void> _handleQuitEvent() async {
    if (mounted && !_actionLoading) {
      setState(() {
        _actionLoading = true;
      });

      try {
        final participantProv = context.read<ParticipantProvider>();
        final currUser = context.read<UserProvider>().user;
        
        if (currUser == null) return;

        final success = await participantProv.quitEvent(
          widget.eventId,
          currUser.id.toString(),
        );

        // Optimistic: if success, remove user from participants immediately
        if (success) {
          participantProv.removeLocalParticipant(
            userId: currUser.id.toString(),
          );
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Te has desanotado del evento'
                  : participantProv.errorMessage ?? 'Error al desanotarse del evento',
            ),
            backgroundColor: success ? AppColors.success : Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _actionLoading = false;
          });
        }
      }
    }
  }

  Future<void> _onRefresh() async {
    final eventProv = context.read<EventProvider>();
    final resProv = context.read<ReservationProvider>();
    final participantProv = context.read<ParticipantProvider>();

    await Future.wait([
      eventProv.loadEvent(widget.eventId),
      resProv.loadReservationsByEvent(widget.eventId),
      participantProv.loadParticipants(widget.eventId),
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
    return Consumer5<EventProvider, ReservationProvider, ParticipantProvider, SportProvider, UserProvider>(
      builder: (context, eventProv, resProv, participantProv, sportProv, userProv, _) {
        // Load participants when event is available (only once)
        if (eventProv.event != null && 
            participantProv.participants.isEmpty && 
            !participantProv.isLoading &&
            eventProv.event!.id.toString() == widget.eventId) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (participantProv.participants.isEmpty && !participantProv.isLoading) {
              participantProv.loadParticipants(widget.eventId);
            }
          });
        }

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
                    _ParticipantsListSection(
                      event: event,
                      currUser: currUser,
                      participantProvider: participantProv,
                      eventId: widget.eventId,
                    ),
                    const SizedBox(height: 16),
                    _ParticipantStatusSection(
                      event: event,
                      currUser: currUser,
                      participantProvider: participantProv,
                    ),
                    const SizedBox(height: 16),
                    _ActionSection(
                      event: event,
                      currUser: currUser,
                      reservations: activeReservations,
                      participantProvider: participantProv,
                      actionLoading: _actionLoading,
                      onJoinEvent: _handleJoinEvent,
                      onQuitEvent: _handleQuitEvent,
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
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 30,
                    color: Colors.grey,
                  ),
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
            _InfoRow(icon: Icons.trending_up, label: 'Nivel', value: Expertise.fromNumber(event.expertise).label),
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
                // TODO: Navigate to payment
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Funcionalidad próximamente')),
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

class _ParticipantsListSection extends StatelessWidget {
  final Event event;
  final User? currUser;
  final ParticipantProvider participantProvider;
  final String eventId;

  const _ParticipantsListSection({
    required this.event,
    required this.currUser,
    required this.participantProvider,
    required this.eventId,
  });

  bool _isOwner() {
    if (currUser == null) return false;
    return currUser!.id ==
        (event.organizerType == OrganizerType.USER
            ? event.userOwner?.id
            : int.tryParse(event.clubOwner?.id.toString() ?? ''));
  }

  Future<void> _handleAcceptParticipant(BuildContext context, Participant participant) async {
    final success = await participantProvider.acceptParticipant(
      eventId,
      participant.userId.toString(),
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Participante aceptado correctamente'
              : participantProvider.errorMessage ?? 'Error al aceptar participante',
        ),
        backgroundColor: success ? AppColors.success : Colors.red,
      ),
    );
  }

  Future<void> _handleRemoveParticipant(BuildContext context, Participant participant) async {
    final success = await participantProvider.removeParticipant(
      eventId,
      participant.userId.toString(),
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Participante eliminado correctamente'
              : participantProvider.errorMessage ?? 'Error al eliminar participante',
        ),
        backgroundColor: success ? AppColors.success : Colors.red,
      ),
    );
  }

  String _getParticipantName(Participant participant) {
    if (participant.firstname != null && participant.lastname != null) {
      return '${participant.firstname} ${participant.lastname}';
    } else if (participant.firstname != null) {
      return participant.firstname!;
    }
    return 'Usuario ${participant.userId}';
  }

  @override
  Widget build(BuildContext context) {
    // Only show for event owner
    if (!_isOwner()) {
      return const SizedBox.shrink();
    }

    // Don't show until participants have been loaded
    if (!participantProvider.hasLoadedOnce) {
      return const SizedBox.shrink();
    }

            final allParticipants = participantProvider.participants;

            // Empty state message (only if event is not finalized)
            if (allParticipants.isEmpty) {
              if (event.status == EventStatus.FINALIZED.value) {
                return const SizedBox.shrink();
              }
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      "Aún no hay participantes",
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }

            // Sort participants: accepted first, then pending
            final sortedParticipants = List<Participant>.from(allParticipants)
              ..sort((a, b) {
                if (a.status == b.status) return 0;
                return a.status ? -1 : 1; // true (accepted) comes first
              });

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Participantes",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: sortedParticipants.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final participant = sortedParticipants[index];
                final participantName = _getParticipantName(participant);
                final isAccepted = participant.status;

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: participant.imageUrl != null && participant.imageUrl!.isNotEmpty
                      ? CircleAvatar(
                          backgroundImage: NetworkImage(participant.imageUrl!),
                          radius: 20,
                        )
                      : CircleAvatar(
                          backgroundColor: Colors.grey[300],
                          radius: 20,
                          child: Text(
                            participant.firstname?.substring(0, 1).toUpperCase() ?? 
                            participant.userId.toString(),
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                          title: Row(
                            children: [
                              Text(
                                participantName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (isAccepted) ...[
                                const SizedBox(width: 8),
                                const Text(
                                  "Aceptado",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                            ],
                          ),
                  subtitle: participant.rating != null && participant.rating! > 0
                      ? Row(
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              '${participant.rating!.toStringAsFixed(1)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            if (participant.count != null && participant.count! > 0)
                              Text(
                                ' (${participant.count} partidos)',
                                style: const TextStyle(fontSize: 12),
                              ),
                          ],
                        )
                      : null,
                  trailing: isAccepted
                      ? IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          tooltip: 'Eliminar participante',
                          onPressed: () => _handleRemoveParticipant(context, participant),
                        )
                      : IconButton(
                          icon: const Icon(Icons.add, color: AppColors.success),
                          tooltip: 'Aceptar participante',
                          onPressed: () => _handleAcceptParticipant(context, participant),
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ParticipantStatusSection extends StatelessWidget {
  final Event event;
  final User? currUser;
  final ParticipantProvider participantProvider;

  const _ParticipantStatusSection({
    required this.event,
    required this.currUser,
    required this.participantProvider,
  });

  String? _getStatusMessage() {
    if (currUser == null) return null;

    // Check if event is finalized
    if (event.status == EventStatus.FINALIZED.value) {
      return 'Evento finalizado!';
    }

    final userStatus = participantProvider.getUserStatus(currUser!.id.toString());
    
    switch (userStatus) {
      case UserStatus.unenrolled:
        return null;
      case UserStatus.requesting:
        return 'Esperando confirmación del creador del evento';
      case UserStatus.enrolled:
        return 'Ya estás anotado al evento!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusMessage = _getStatusMessage();
    
    if (statusMessage == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        statusMessage,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _ActionSection extends StatelessWidget {
  final Event event;
  final User? currUser;
  final List<Reservation> reservations;
  final ParticipantProvider participantProvider;
  final bool actionLoading;
  final VoidCallback onJoinEvent;
  final VoidCallback onQuitEvent;

  const _ActionSection({
    required this.event,
    required this.currUser,
    required this.reservations,
    required this.participantProvider,
    required this.actionLoading,
    required this.onJoinEvent,
    required this.onQuitEvent,
  });

  bool _isOwner() {
    if (currUser == null) return false;
    return currUser!.id ==
        (event.organizerType == OrganizerType.USER
            ? event.userOwner?.id
            : int.tryParse(event.clubOwner?.id.toString() ?? ''));
  }

  bool _allReservationsCancelled() {
    return reservations.every((r) => r.status == ReservationStatus.cancelled);
  }

  bool _shouldShowButtons() {
    if (currUser == null) return false;
    if (event.status == EventStatus.FINALIZED.value || 
        event.status == EventStatus.IN_PROGRESS.value) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldShowButtons()) {
      return const SizedBox.shrink();
    }

    final bool isOwner = _isOwner();
    final bool hasReservation = reservations.isNotEmpty;
    final bool allCancelled = _allReservationsCancelled();

    // Owner: Show "Buscar Canchas" button if no reservations or all cancelled
    if (isOwner && (!hasReservation || allCancelled)) {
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

    // Non-owner: Show join/quit button based on user status
    if (!isOwner) {
      // Don't show button until participants have been loaded at least once
      if (!participantProvider.hasLoadedOnce) {
        return const SizedBox.shrink();
      }

      final userStatus = participantProvider.getUserStatus(currUser!.id.toString());
      
      if (userStatus == UserStatus.unenrolled) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: actionLoading ? null : onJoinEvent,
            icon: actionLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.person_add, color: Colors.white),
            label: Text(
              actionLoading ? "Anotando..." : "Anotarme",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        );
      } else {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: actionLoading ? null : onQuitEvent,
            icon: actionLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.person_remove, color: Colors.white),
            label: Text(
              actionLoading ? "Desanotando..." : "Desanotarme",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        );
      }
    }

    return const SizedBox.shrink();
  }
}