import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/providers/club_provider.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import '../models/court_availability.dart';

/// Card component to preview a field and one available slot, including club
/// info and a call-to-action to book.
class CourtCard extends StatefulWidget {
  final Field field;
  final CourtAvailability availableSlot;
  final Map<String, dynamic>? eventData;
  final Future<void> Function(BuildContext ctx, Field field, String name, String price, CourtAvailability? selectedSlot) onBook;

  const CourtCard({
    super.key,
    required this.field,
    required this.availableSlot,
    required this.eventData,
    required this.onBook,
  });

  @override
  State<CourtCard> createState() => _CourtCardState();
}

class _CourtCardState extends State<CourtCard> {

  /// Display name of the first sport available for the field.
  String get sportDisplayName {
    if (widget.field.sportsOrEmpty.isNotEmpty) {
      return widget.field.sportsOrEmpty.first.name;
    }
    return 'Deporte';
  }

  /// Human-readable duration inferred from slot start/end times.
  String get slotDuration {
    // Calculate duration from start and end time
    final start = DateTime.parse('2025-01-01 ${widget.availableSlot.startTime}');
    final end = DateTime.parse('2025-01-01 ${widget.availableSlot.endTime}');
    final duration = end.difference(start).inMinutes;
    return '${duration} MIN';
  }

  /// Display label with date and start time for the slot.
  String get slotDateTime {
    return '${widget.availableSlot.availabilityDate} - ${widget.availableSlot.startTime.substring(0, 5)} hs';
  }

  /// Loads club info and builds the clickable booking card.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ClubProvider()..loadClubById(widget.field.clubId),
      child: Consumer<ClubProvider>(
        builder: (context, clubProvider, _) {
          final price = '\$${widget.field.cost}';
          final clubName = clubProvider.club?.name ?? 'Club desconocido';
          final locationName = clubProvider.club?.location?.locality ?? 'Ubicación no disponible';

          return GestureDetector(
      onTap: () => widget.onBook(context, widget.field, widget.field.name, price, widget.availableSlot),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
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
          children: [
          // Main card content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Club name
                Text(
                  clubName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                // Field name
                Text(
                  widget.field.name,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                // Capacity
                Text(
                  'Capacidad: ${widget.field.capacity} jugadores',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 12),
                // Price and duration row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      price,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      slotDuration,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Blue footer bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  slotDateTime,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textOnPrimary,
                  ),
                ),
                Text(
                  locationName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textOnPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
          );
        },
      ),
    );
  }

}

