import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';
import 'package:sportsmatch_plus/models/participant.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:sportsmatch_plus/widgets/rating_modal.dart';
import 'package:url_launcher/url_launcher.dart';

const String DEFAULT_PROFILE_URL = "https://new-sportsmatch-user-pictures-2025.s3.us-east-1.amazonaws.com/avatars/default-profile.png";

/// Card to display a participant with owner actions: accept/remove, contact,
/// and rate after the event is finalized.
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
  String? _userImageUrl;

  @override
  void initState() {
    super.initState();
    _userAccepted = widget.participant.status;
    _isRated = widget.participant.isRated ?? false;
    _loadUserImage();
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
    if (widget.participant.userId != oldWidget.participant.userId) {
      _loadUserImage();
    }
  }

  /// Loads user image URL if present in participant.
  Future<void> _loadUserImage() async {
    // Use participant's imageUrl if available
    if (widget.participant.imageUrl != null && widget.participant.imageUrl!.isNotEmpty) {
      setState(() {
        _userImageUrl = widget.participant.imageUrl;
      });
    }
  }

  /// Accepts a participant via callback and optionally refetches.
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

  /// Opens rating dialog and triggers refetch on submit.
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

  /// Launches WhatsApp for the participant's phone if available.
  Future<void> _sendMessage() async {
    final phoneNumber = widget.participant.phoneNumber;
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      final firstName = widget.participant.firstname ?? 'participante';
      // Format phone number (remove spaces, +, etc. for WhatsApp URL)
      final cleanPhone = phoneNumber.replaceAll(RegExp(r'[\s\+\-\(\)]'), '');
      
      // Use WhatsApp URL format: https://wa.me/{phone}
      final whatsappUrl = Uri.parse('https://wa.me/$cleanPhone');
      
      try {
        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al abrir WhatsApp para $firstName')),
          );
        }
      }
    }
  }

  /// Chooses the appropriate trailing button depending on event/rating state.
  Widget _renderButton() {
    // If event is not finalized, show phone button
    if (widget.eventStatus != EventStatus.FINALIZED.value) {
      return GestureDetector(
        onTap: _sendMessage,
        child: Container(
          padding: const EdgeInsets.all(4),
          margin: const EdgeInsets.only(right: 8),
          child: const Icon(Icons.phone, size: 26, color: Colors.green),
        ),
      );
    }

    // If event is finalized and not rated, show rating button
    if (widget.eventStatus == EventStatus.FINALIZED.value && !_isRated) {
      return GestureDetector(
        onTap: _showRatingModal,
        child: Container(
          padding: const EdgeInsets.all(4),
          margin: const EdgeInsets.only(right: 8),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star, size: 22, color: AppColors.secondary),
              SizedBox(width: 4),
              Text(
                'Puntuar',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // If rated, show "Calificado" text
    return const Text(
      'Calificado',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  /// Builds the participant row with avatar, name, rating and actions.
  @override
  Widget build(BuildContext context) {
    final participant = widget.participant;
    final firstName = participant.firstname ?? 'Usuario ${participant.userId}';
    
    // Get rating from participant.rating (which should be a double)
    final rating = participant.rating ?? 0.0;
    final ratingDisplay = rating.toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // User metadata container (matching React Native layout)
          Row(
            children: [
              CircleAvatar(
                radius: 36, // 72px / 2 = 36
                backgroundColor: Colors.grey[300],
                backgroundImage: (_userImageUrl != null && _userImageUrl!.isNotEmpty)
                    ? NetworkImage(_userImageUrl!)
                    : widget.participant.imageUrl != null && widget.participant.imageUrl!.isNotEmpty
                        ? NetworkImage(widget.participant.imageUrl!)
                        : const NetworkImage(DEFAULT_PROFILE_URL),
                onBackgroundImageError: (_, __) {},
              ),
              const SizedBox(width: 8),
              // Text container (centered like React Native)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 120, // maxWidth like React Native
                    child: Text(
                      firstName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 16, color: AppColors.secondary),
                      const SizedBox(width: 4),
                      Text(
                        '$ratingDisplay / 5',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Action buttons
          if (!_userAccepted)
            Row(
              children: [
                GestureDetector(
                  onTap: widget.onRemove,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.close, size: 30, color: Colors.red),
                  ),
                ),
                GestureDetector(
                  onTap: _handleAcceptUser,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.check, size: 30, color: Colors.green),
                  ),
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


