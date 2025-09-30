import 'package:flutter/material.dart';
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

class EventDetailScreen extends StatefulWidget {
  final String eventId;

  const EventDetailScreen({
    super.key,
    required this.eventId,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // Post-frame callback: safe way to call providers after widget is mounted
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    if (_initialized) return;
    setState(() => _isLoading = true);

    try {
      final eventProv = context.read<EventProvider>();
      final resProv = context.read<ReservationProvider>();
      final sportProv = context.read<SportProvider>();
      final userProv = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();

      await Future.wait([
        eventProv.loadEvent(widget.eventId),
        resProv.loadReservationsByEvent(widget.eventId),
        sportProv.loadSports(),
        userProv.loadUser(authProvider.userId.toString()),
      ]);

      _initialized = true;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    _initialized = false;
    await _loadInitialData();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer4<EventProvider, ReservationProvider, SportProvider, UserProvider>(
      builder: (context, eventProv, resProv, sportProv, userProv, _) {
        final Event? event = eventProv.event;
        final List<Reservation> reservations = resProv.reservations;
        final List<Sport> sports = sportProv.sports;
        final User? currUser = userProv.user;

        if (_isLoading || event == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Resolve sport name from provider
        final String sportName = sports
            .firstWhere(
              (s) => s.id.toString() == event.sportId.toString(),
          orElse: () => Sport(id: 0, name: "Deporte desconocido"),
        )
            .name;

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
                    _ReservationSection(reservations: reservations),
                    const SizedBox(height: 16),
                    _ActionSection(event: event, currUser: currUser, reservations: reservations),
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sportName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Deporte: $sportName"),
            Text("Fecha: ${event.formattedDate}"),
            Text("Hora: ${event.formattedTime}"),
          ],
        ),
      ),
    );
  }
}

class _ReservationSection extends StatelessWidget {
  final List<Reservation> reservations;

  const _ReservationSection({required this.reservations});

  String _getCourtName(String fieldId) {
    return ""; // TODO
  }

  @override
  Widget build(BuildContext context) {
    if (reservations.isEmpty) {
      return const Text("No hay reservas asociadas aún.");
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: reservations.map((r) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text("Reserva en ${_getCourtName(r.eventId) ?? 'Cancha'}"),
            subtitle: Text("Estado: ${r.status}"),
            onTap: () {
              // TODO: navigate to ReservationDetail
            },
          ),
        );
      }).toList(),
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
    final bool isOwner = currUser?.id == event.ownerId.toString();
    final bool hasReservation = reservations.isNotEmpty;

    if (isOwner && !hasReservation) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
        onPressed: () {
          // TODO: go to court search screen
        },
        child: const Text("Buscar Canchas"),
      );
    }

    if (!isOwner) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
        onPressed: () {
          // TODO: join/quit event via EventProvider
        },
        child: const Text("Anotarme"),
      );
    }

    return const SizedBox.shrink();
  }
}

