import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/constants/expertise.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/reservation.dart';
import 'package:sportsmatch_plus/providers/event_owner_provider.dart';
import 'package:sportsmatch_plus/providers/reservation_provider.dart';
import 'package:sportsmatch_plus/providers/single_field_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;

  const EventCard({
    super.key,
    required this.event,
    this.onTap,
  });

  String _getSportName(int sportId, BuildContext rootContext) {
    return rootContext.read<SportProvider>().sports.firstWhere(
          (s) => s.id == sportId,
      orElse: () => throw Exception('Deporte no encontrado'),
    ).name;
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ReservationProvider()
            ..loadReservationsByEvent(event.id.toString()),
        ),
        ChangeNotifierProvider(
          create: (_) => EventOwnerProvider()..loadOwner(event),
        ),
      ],
      child: Consumer2<ReservationProvider, EventOwnerProvider>(
        builder: (context, reservationProvider, ownerProvider, child) {
          if (reservationProvider.isLoading || ownerProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final error = reservationProvider.errorMessage ?? ownerProvider.errorMessage;
          if (error != null) {
            return Center(child: Text(error));
          }

          final reservations = reservationProvider.reservations;
          final Reservation? firstReservation =
          reservations.isNotEmpty ? reservations.first : null;

          return MultiProvider(
            providers: [
              if (firstReservation != null)
                ChangeNotifierProvider(
                  create: (_) =>
                  SingleFieldProvider()..loadField(int.parse(firstReservation.fieldId)),
                ),
            ],
            child: Consumer<SingleFieldProvider>(
              builder: (context, fieldProvider, _) {
                final Field? field = fieldProvider.field;
                final organizerName = ownerProvider.getOwnerName();

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: InkWell(
                    onTap: () {
                      onTap?.call();
                      context.goNamed(
                        RouteNames.eventDetails,
                        pathParameters: {'eventId': event.id.toString()},
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Sport + Level
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildChip(
                                label: _getSportName(event.sportId, context),
                                color: AppColors.primary,
                              ),
                              _buildChip(
                                label: Expertise.fromNumber(event.expertise).label,
                                color: _getLevelColor(
                                  Expertise.fromNumber(event.expertise).label,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Date + time
                          Row(
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 16, color: AppColors.textSecondary),
                              const SizedBox(width: 8),
                              Text(
                                '${event.formattedDate} - ${event.formattedTime}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Location
                          Row(
                            children: [
                              const Icon(Icons.location_on,
                                  size: 16, color: AppColors.textSecondary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  event.location,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 14,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Field (if exists)
                          if (field != null)
                            Row(
                              children: [
                                const Icon(Icons.sports_tennis,
                                    size: 16, color: AppColors.success),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Cancha: ${field.name}',
                                    style: const TextStyle(
                                      color: AppColors.success,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 12),

                          // Missing players + duration
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.people,
                                      size: 16, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Faltan ${event.remaining} jugadores',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.schedule,
                                      size: 16, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${event.duration}min',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Organizer
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Creado por $organizerName',
                                style: const TextStyle(
                                  color: AppColors.textLight,
                                  fontSize: 12,
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios,
                                  size: 16, color: AppColors.textLight),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildChip({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _getLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'principiante':
        return Colors.green;
      case 'intermedio':
        return Colors.orange;
      case 'avanzado':
        return Colors.red;
      default:
        return AppColors.primary;
    }
  }
}
