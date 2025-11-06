import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/constants/expertise.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/providers/event_owner_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

/// Card variant for events owned by the current user, optionally showing
/// reservation info and supporting refetch after navigating back.
class MyEventCard extends StatelessWidget {
  final Event event;
  final bool hasReservation;
  final Future<void> Function()? onRefetch;

  const MyEventCard({
    super.key,
    required this.event,
    required this.hasReservation,
    this.onRefetch,
  });

  /// Provides [EventOwnerProvider] and renders the card once owner is resolved.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EventOwnerProvider()..loadOwner(event),
      child: Consumer<EventOwnerProvider>(
        builder: (context, ownerProvider, child) {
          if (ownerProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (ownerProvider.errorMessage != null) {
            return Center(child: Text(ownerProvider.errorMessage!));
          }

          return _buildCard(context, ownerProvider);
        },
      ),
    );
  }

  /// Internal builder for the card body.
  Widget _buildCard(BuildContext context, EventOwnerProvider ownerProvider) {
    final organizerName = ownerProvider.getOwnerName();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () async {
          // Usar pushNamed con la ruta nombrada y pathParameters para que la URL muestre el ID
          // pushNamed apila la ruta en el stack, permitiendo volver atrás con el botón back
          await context.pushNamed(
            RouteNames.eventDetailsDeepLink,
            pathParameters: {'eventId': event.id.toString()},
          );
          // Refetch event data after returning from detail screen
          if (onRefetch != null) {
            await onRefetch!();
          }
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
                  Consumer<SportProvider>(
                    builder: (context, sportProvider, _) {
                      final sport = sportProvider.sports.firstWhere(
                            (s) => s.id == event.sportId,
                        orElse: () => throw Exception('Sport not found'),
                      );
                      return _buildChip(
                        label: sport.name,
                        color: AppColors.primary,
                      );
                    },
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

              // Reservation indicator (if has reservation)
              if (hasReservation)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle,
                          size: 16, color: AppColors.success),
                      const SizedBox(width: 4),
                      const Text(
                        'Tiene reserva',
                        style: TextStyle(
                          color: AppColors.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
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
  }

  /// Small colored chip used for sport/level labels.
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

  /// Maps a level label to a representative color.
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

