import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';
import 'package:sportsmatch_plus/constants/user_status.dart';
import 'package:sportsmatch_plus/models/participant.dart';
import 'package:sportsmatch_plus/services/participant_service.dart';

/// Manages participants for an event, including loading, joining,
/// accepting, quitting and status helpers. Wraps [ParticipantService]
/// and exposes reactive state via [ChangeNotifier].
class ParticipantProvider with ChangeNotifier {
  final ParticipantService _participantService;
  final Logger _logger = Logger('ParticipantProvider');

  ParticipantProvider({ParticipantService? participantService})
      : _participantService = participantService ?? ParticipantService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Participant> _participants = [];
  bool _hasLoadedOnce = false; // Track if participants have been loaded at least once
  bool _isDisposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Participant> get participants => List.unmodifiable(_participants);
  bool get hasLoadedOnce => _hasLoadedOnce;

  /// Get pending participants (status = false)
  List<Participant> get pendingParticipants =>
      _participants.where((p) => !p.status).toList();

  /// Get accepted participants (status = true)
  List<Participant> get acceptedParticipants =>
      _participants.where((p) => p.status).toList();

  /// Get participant count by status
  int get pendingCount => pendingParticipants.length;
  int get acceptedCount => acceptedParticipants.length;

  /// Marks provider as disposed and calls super.dispose().
  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  /// Loads participants for an event.
  /// Optionally filter by [status]. Notifies listeners on updates.
  Future<void> loadParticipants(
      String eventId, {
        EventStatus? status,
      }) async {
    // Prevent multiple simultaneous loads
    if (_isLoading) {
      _logger.info('Participants already loading, skipping duplicate request');
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    if (!_isDisposed) notifyListeners();

    try {
      _participants = await _participantService.fetchParticipants(
        eventId,
        status: status,
      );
      _hasLoadedOnce = true; // Mark as loaded
      _logger.info('Loaded ${_participants.length} participants');
    } catch (e) {
      _errorMessage = 'Error cargando participantes';
      _hasLoadedOnce = true; // Mark as attempted even on error
      _logger.severe('Error loading participants: $e');
      _participants = [];
    } finally {
      _isLoading = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  /// Optimistically add or update a participant locally.
  /// Useful to immediately reflect UI state after a successful API call.
  void upsertLocalParticipant({
    required String eventId,
    required String userId,
    required bool status,
    String? firstname,
    String? lastname,
    String? email,
    String? phoneNumber,
    String? imageUrl,
    double? rating,
    int? count,
    bool? isRated,
  }) {
    try {
      final int parsedEventId = int.tryParse(eventId) ?? 0;
      final int parsedUserId = int.tryParse(userId) ?? 0;

      final existingIndex = _participants.indexWhere((p) => p.userId == parsedUserId);
      final now = DateTime.now();
      if (existingIndex >= 0) {
        final existing = _participants[existingIndex];
        _participants[existingIndex] = Participant(
          id: existing.id,
          userId: existing.userId,
          status: status,
          eventId: parsedEventId != 0 ? parsedEventId : existing.eventId,
          createdAt: existing.createdAt,
          updatedAt: now,
          firstname: firstname ?? existing.firstname,
          lastname: lastname ?? existing.lastname,
          email: email ?? existing.email,
          phoneNumber: phoneNumber ?? existing.phoneNumber,
          imageUrl: imageUrl ?? existing.imageUrl,
          rating: rating ?? existing.rating,
          count: count ?? existing.count,
          isRated: isRated ?? existing.isRated,
        );
      } else {
        _participants = [
          ..._participants,
          Participant(
            id: 0,
            userId: parsedUserId,
            status: status,
            eventId: parsedEventId,
            createdAt: now,
            updatedAt: now,
            firstname: firstname,
            lastname: lastname,
            email: email,
            phoneNumber: phoneNumber,
            imageUrl: imageUrl,
            rating: rating,
            count: count,
            isRated: isRated,
          ),
        ];
      }
      _hasLoadedOnce = true;
      notifyListeners();
    } catch (e) {
      _logger.warning('Optimistic upsert failed: $e');
    }
  }

  /// Optimistically removes a participant locally (e.g., after quit).
  void removeLocalParticipant({
    required String userId,
  }) {
    try {
      final int parsedUserId = int.tryParse(userId) ?? -1;
      _participants.removeWhere((p) => p.userId == parsedUserId);
      _hasLoadedOnce = true;
      notifyListeners();
    } catch (e) {
      _logger.warning('Optimistic remove failed: $e');
    }
  }

  /// Joins an event as a participant.
  Future<bool> joinEvent(String eventId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _participantService.joinNewEvent(eventId, userId);
      if (success) {
        // Reload participants to get updated list
        await loadParticipants(eventId);
        // **(note: loadParticipants already calls notifyListeners)**
        _logger.info('Successfully joined event');
      } else {
        _errorMessage = 'Error al anotarse al evento';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Error al anotarse al evento: $e';
      _logger.severe('Error joining event: $e');
      return false;
    } finally {
      // loadParticipants already manages its own loading state and calls notifyListeners
      // Only set loading false if there was an error (success case already handled by loadParticipants)
      if (_isLoading) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Accepts a participant request (owner action).
  Future<bool> acceptParticipant(String eventId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success =
          await _participantService.acceptParticipant(eventId, userId);
      if (success) {
        // Optimistically update participant status to accepted
        final existingIndex = _participants.indexWhere(
          (p) => p.userId.toString() == userId,
        );
        if (existingIndex >= 0) {
          final existing = _participants[existingIndex];
          _participants[existingIndex] = Participant(
            id: existing.id,
            userId: existing.userId,
            status: true, // accepted
            eventId: existing.eventId,
            createdAt: existing.createdAt,
            updatedAt: DateTime.now(),
            firstname: existing.firstname,
            lastname: existing.lastname,
            email: existing.email,
            phoneNumber: existing.phoneNumber,
            imageUrl: existing.imageUrl,
            rating: existing.rating,
            count: existing.count,
            isRated: existing.isRated,
          );
        }
        _logger.info('Successfully accepted participant');
      } else {
        _errorMessage = 'Error al aceptar participante';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Error al aceptar participante: $e';
      _logger.severe('Error accepting participant: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Quits/leaves an event (participant action).
  Future<bool> quitEvent(String eventId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _participantService.quitEvent(eventId, userId);
      if (success) {
        // Reload participants to ensure consistency with backend
        await loadParticipants(eventId);
        _logger.info('Successfully quit event');
      } else {
        _errorMessage = 'Error al desanotarse del evento';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Error al desanotarse del evento: $e';
      _logger.severe('Error quitting event: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Removes a participant as owner (owner action).
  Future<bool> removeParticipant(String eventId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success =
          await _participantService.removeParticipantAsOwner(eventId, userId);
      if (success) {
        // Remove participant from local list
        _participants.removeWhere((p) => p.userId.toString() == userId);
        _logger.info('Successfully removed participant');
      } else {
        _errorMessage = 'Error al eliminar participante';
      }
      return success;
    } catch (e) {
      _errorMessage = 'Error al eliminar participante: $e';
      _logger.severe('Error removing participant: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clears participants list and resets loaded flag.
  void clearParticipants() {
    _participants = [];
    _errorMessage = null;
    _hasLoadedOnce = false; // Reset flag when clearing
    notifyListeners();
  }

  /// Gets user's participation status for an event.
  /// Returns [UserStatus] based on whether the user participates and their status.
  UserStatus getUserStatus(String userId) {
    try {
      final participant = _participants.firstWhere(
        (p) => p.userId.toString() == userId,
      );
      // If participant is found, check their status
      if (participant.status) {
        return UserStatus.enrolled; // Accepted
      } else {
        return UserStatus.requesting; // Pending
      }
    } catch (e) {
      // User not found in participants list
      return UserStatus.unenrolled;
    }
  }

  /// Gets user's participation status (boolean version for backward compatibility).
  /// Returns: null if not participating, false if pending, true if accepted.
  bool? getUserParticipationStatus(String userId) {
    try {
      final participant = _participants.firstWhere(
        (p) => p.userId.toString() == userId,
      );
      return participant.status;
    } catch (e) {
      return null; // User is not a participant
    }
  }

  /// Checks if the user is participating (either pending or accepted).
  bool isUserParticipating(String userId) {
    return _participants.any((p) => p.userId.toString() == userId);
  }

  /// Checks if the user is an accepted participant.
  bool isUserAccepted(String userId) {
    try {
      final status = getUserParticipationStatus(userId);
      return status == true;
    } catch (e) {
      return false;
    }
  }

  /// Checks if the user has a pending participation.
  bool isUserPending(String userId) {
    try {
      final status = getUserParticipationStatus(userId);
      return status == false;
    } catch (e) {
      return false;
    }
  }
}

