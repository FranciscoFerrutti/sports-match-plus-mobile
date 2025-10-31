import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';
import 'package:sportsmatch_plus/models/participant.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:sportsmatch_plus/widgets/rating_modal.dart';

class OwnerParticipantCard extends StatefulWidget {
  final Participant participant;
  final String eventId;
  final int eventStatus;
  final VoidCallback? onAccept;
  final VoidCallback? onRemove;
  final VoidCallback? onRefetchEvent;

  const OwnerParticipantCard({
    super.key,
    required this.participant,
    required this.eventId,
    required this.eventStatus,
    this.onAccept,
    this.onRemove,
    this.onRefetchEvent,
  });

  @override
  State<OwnerParticipantCard> createState() => _OwnerParticipantCardState();
}

class _OwnerParticipantCardState extends State<OwnerParticipantCard> {
  bool _userAccepted = false;
  bool _isRated = false;

  @override
  void initState() {
    super.initState();
    _userAccepted = widget.participant.status;
    _isRated = widget.participant.isRated ?? false;
  }

  @override
  void didUpdateWidget(OwnerParticipantCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.participant.status != _userAccepted) {
      setState(() {
        _userAccepted = widget.participant.status;
      });
    }
    if (widget.participant.isRated != _isRated) {
      setState(() {
        _isRated = widget.participant.isRated ?? false;
      });
    }
  }

  Future<void> _handleAcceptUser() async {
    if (widget.onAccept != null) {
      widget.onAccept!();
      setState(() {
        _userAccepted = true;
      });
      if (widget.onRefetchEvent != null) {
        widget.onRefetchEvent!();
      }
    }
  }

  void _showRatingModal() {
    showDialog(
      context: context,
      builder: (context) => RatingModal(
        participantName: widget.participant.firstname ?? 'Usuario ${widget.participant.userId}',
        participantId: widget.participant.userId.toString(),
        eventId: widget.eventId,
        onRatingSubmitted: () {
          setState(() {
            _isRated = true;
          });
          if (widget.onRefetchEvent != null) {
            widget.onRefetchEvent!();
          }
        },
        onCancel: () {},
      ),
    );
  }

  Widget _renderButton() {
    // If event is not finalized, show call/contact button and remove button
    if (widget.eventStatus != EventStatus.FINALIZED.value) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.participant.phoneNumber != null && widget.participant.phoneNumber!.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.phone, color: Colors.green, size: 26),
              tooltip: 'Llamar',
              onPressed: () {
                // TODO: Implement phone call or WhatsApp
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Contactar a ${widget.participant.firstname ?? 'participante'}')),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.close, size: 30, color: Colors.red),
            tooltip: 'Eliminar participante',
            onPressed: widget.onRemove,
          ),
        ],
      );
    }

    // If event is finalized and not rated, show rating button
    if (widget.eventStatus == EventStatus.FINALIZED.value && !_isRated) {
      return InkWell(
        onTap: _showRatingModal,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.star, size: 22, color: AppColors.primary),
              SizedBox(width: 4),
              Text(
                'Puntuar',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // If rated, show "Calificado" text
    if (_isRated) {
      return const Text(
        'Calificado',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final participant = widget.participant;
    final firstName = participant.firstname ?? 'Usuario ${participant.userId}';
    final rating = participant.rating ?? 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(5),
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // User metadata container
          Expanded(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: participant.imageUrl != null && participant.imageUrl!.isNotEmpty
                      ? NetworkImage(participant.imageUrl!)
                      : const NetworkImage("https://new-sportsmatch-user-pictures.s3.us-east-1.amazonaws.com/avatars/default-profile.png"),
                  onBackgroundImageError: (_, __) {},
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        firstName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            '${rating.toStringAsFixed(1)} / 5',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Action buttons
          if (!_userAccepted)
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close, size: 30, color: Colors.red),
                  tooltip: 'Rechazar',
                  onPressed: widget.onRemove,
                ),
                IconButton(
                  icon: const Icon(Icons.check, size: 30, color: Colors.green),
                  tooltip: 'Aceptar',
                  onPressed: _handleAcceptUser,
                ),
              ],
            )
          else
            _renderButton(),
        ],
      ),
    );
  }
}


