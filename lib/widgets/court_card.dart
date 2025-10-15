import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import '../models/court_availability.dart';

class CourtCard extends StatefulWidget {
  final Field field;
  final List<CourtAvailability> availableSlots;
  final Future<void> Function(BuildContext ctx, Field field, String name, String price, CourtAvailability? selectedSlot) onBook;

  const CourtCard({
    super.key,
    required this.field,
    required this.availableSlots,
    required this.onBook,
  });

  @override
  State<CourtCard> createState() => _CourtCardState();
}

class _CourtCardState extends State<CourtCard> {
  CourtAvailability? _selectedSlot;

  String get clubDisplayName {
    if (widget.field.club != null) {
      if (widget.field.club!.name.isNotEmpty) return widget.field.club!.name;
      if (widget.field.club!.location?.locality.isNotEmpty == true) {
        return widget.field.club!.location!.locality;
      }
      return 'Club sin nombre';
    }
    return 'Club desconocido';
  }

  @override
  Widget build(BuildContext context) {
    final sport = widget.field.sportsOrEmpty.isNotEmpty ? widget.field.sportsOrEmpty.first.name : 'Deporte';
    final duration = '90 MIN'; // Default duration
    final dateTime = 'Fecha seleccionada';
    final price = '\$${widget.field.cost}';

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
          _Header(widget.field.name, sport, widget.field.capacity.toString(), duration, price),
          const SizedBox(height: 12),
          _Footer(dateTime, clubDisplayName),
          const SizedBox(height: 12),
          _buildAvailableSlotsSection(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedSlot != null 
                ? () => widget.onBook(context, widget.field, widget.field.name, price, _selectedSlot)
                : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _selectedSlot != null ? AppColors.primary : Colors.grey,
                foregroundColor: AppColors.textOnPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(_selectedSlot != null ? 'Reservar Cancha' : 'Selecciona un horario'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailableSlotsSection() {
    if (widget.availableSlots.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No hay horarios disponibles',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Horarios disponibles:',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 30,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: widget.availableSlots.length,
            itemBuilder: (context, index) {
              final slot = widget.availableSlots[index];
              final isSelected = _selectedSlot?.id == slot.id;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedSlot = isSelected ? null : slot;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected 
                      ? AppColors.primary.withOpacity(0.2)
                      : AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected 
                        ? AppColors.primary
                        : AppColors.success.withOpacity(0.3)
                    ),
                  ),
                  child: Text(
                    '${slot.startTime.substring(0, 5)}-${slot.endTime.substring(0, 5)}',
                    style: TextStyle(
                      fontSize: 10, 
                      color: isSelected ? AppColors.primary : AppColors.success,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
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

