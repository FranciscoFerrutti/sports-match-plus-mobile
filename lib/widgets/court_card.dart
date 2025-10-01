import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

class CourtCard extends StatelessWidget {
  final Field field;
  final Map<String, dynamic>? eventData;
  final void Function(String name, String price) onBook;

  const CourtCard({
    super.key,
    required this.field,
    required this.eventData,
    required this.onBook,
  });

  String get clubDisplayName {
    if (field.club != null) {
      if (field.club!.name.isNotEmpty) return field.club!.name;
      if (field.club!.location?.locality.isNotEmpty == true) {
        return field.club!.location!.locality;
      }
      return 'Club sin nombre';
    }
    return 'Club desconocido';
  }

  @override
  Widget build(BuildContext context) {
    final sport = field.sportsOrEmpty.isNotEmpty ? field.sportsOrEmpty.first.name : 'Deporte';
    final duration = '${eventData?['duration'] ?? '90'} MIN';
    final dateTime = '${eventData?['date'] ?? ''} - ${eventData?['time'] ?? ''} hs';
    final price = '\$${field.cost}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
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
          _Header(field.name, sport, field.capacity.toString(), duration, price),
          const SizedBox(height: 12),
          _Footer(dateTime, clubDisplayName),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => onBook(field.name, price),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Reservar Cancha'),
            ),
          ),
        ],
      ),
    );
  }
}

/// -------------------- Subwidgets de CourtCard --------------------

class _Header extends StatelessWidget {
  final String name, sport, capacity, duration, price;
  const _Header(this.name, this.sport, this.capacity, this.duration, this.price);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              Text(sport, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              Text('Capacidad: $capacity', style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(duration, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.success)),
            ),
            const SizedBox(height: 4),
            Text(price, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          ],
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  final String dateTime, location;
  const _Footer(this.dateTime, this.location);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(dateTime, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
        Text(location, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
      ],
    );
  }
}

