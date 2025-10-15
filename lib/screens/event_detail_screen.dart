import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/models/reservation.dart';
import 'package:sportsmatch_plus/models/sport.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/providers/reservation_provider.dart';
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
        // SportProvider and UserProvider should already be global,
        // but if not, you can add them here too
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
                    _EventDescription(event: event),
                    const SizedBox(height: 16),
                    _ReservationSection(reservations: reservations),
                    const SizedBox(height: 16),
                    _ActionSection(
                      event: event,
                      currUser: currUser,
                      reservations: reservations,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    sportName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${event.remaining} faltan',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _InfoRow(icon: Icons.calendar_today, label: 'Fecha', value: event.formattedDate),
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.access_time, label: 'Hora', value: event.formattedTime),
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.location_on, label: 'Ubicación', value: event.location),
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.schedule, label: 'Duración', value: '${event.duration} min'),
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

class _EventDescription extends StatelessWidget {
  final Event event;

  const _EventDescription({required this.event});

  @override
  Widget build(BuildContext context) {
    if (event.description.isEmpty) {
      return const SizedBox.shrink();
    }

     return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Descripción',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              event.description,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReservationSection extends StatelessWidget {
  final List<Reservation> reservations;

  const _ReservationSection({required this.reservations});

  @override
  Widget build(BuildContext context) {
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

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reservas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...reservations.map((r) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.success),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cancha Reservada',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Estado: ${r.status}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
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