import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

/// Modal dialog that lets the owner rate a participant from 1–5.
class RatingModal extends StatefulWidget {
  final String participantName;
  final String participantId;
  final String eventId;
  final VoidCallback onRatingSubmitted;
  final VoidCallback onCancel;

  const RatingModal({
    super.key,
    required this.participantName,
    required this.participantId,
    required this.eventId,
    required this.onRatingSubmitted,
    required this.onCancel,
  });

  @override
  State<RatingModal> createState() => _RatingModalState();
}

class _RatingModalState extends State<RatingModal> {
  int _selectedRating = 3;

  /// Sends the selected rating through [UserProvider] and notifies the caller.
  Future<void> _submitRating() async {
    final userProvider = context.read<UserProvider>();
    final success = await userProvider.rateUser(
      widget.eventId,
      _selectedRating.toDouble(),
      widget.participantId,
    );

    if (!mounted) return;

    Navigator.of(context).pop(); // Close dialog

    if (success) {
      widget.onRatingSubmitted();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al enviar la puntuación'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Builds the dialog with selectable rating chips and action buttons.
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '¿Cómo fue jugar con este participante?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Simple rating buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final rating = index + 1;
                final isSelected = _selectedRating == rating;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedRating = rating;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.amber : Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? Colors.amber.shade700 : Colors.grey,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star,
                          color: isSelected ? Colors.white : Colors.grey[600],
                          size: 30,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getRatingLabel(rating),
                          style: TextStyle(
                            fontSize: 10,
                            color: isSelected ? Colors.white : Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
              Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onCancel();
                  },
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: _submitRating,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text('Enviar puntuación'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Returns a label for a given rating value.
  String _getRatingLabel(int rating) {
    switch (rating) {
      case 1:
        return 'Muy malo';
      case 2:
        return 'Malo';
      case 3:
        return 'Normal';
      case 4:
        return 'Bueno';
      case 5:
        return 'Muy bueno';
      default:
        return '';
    }
  }
}

