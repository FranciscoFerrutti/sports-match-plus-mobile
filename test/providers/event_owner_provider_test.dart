import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/event_owner_provider.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:sportsmatch_plus/models/club.dart';

void main() {
  late EventOwnerProvider eventOwnerProvider;

  setUp(() {
    eventOwnerProvider = EventOwnerProvider();
  });

  group('EventOwnerProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(eventOwnerProvider.isLoading, false);
        expect(eventOwnerProvider.errorMessage, isNull);
        expect(eventOwnerProvider.event, isNull);
        expect(eventOwnerProvider.user, isNull);
        expect(eventOwnerProvider.club, isNull);
      });
    });

    group('loadOwner', () {
      test('should load user owner when organizerType is USER', () async {
        // Create mock event with USER organizer
        // Expected: user is set, club is null
      });

      test('should load club owner when organizerType is CLUB', () async {
        // Create mock event with CLUB organizer
        // Expected: club is set, user is null
      });

      test('should set loading state during load', () async {
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when userOwner is missing', () async {
        // Create event with USER organizer but null userOwner
        // Expected: errorMessage is set
      });

      test('should set error message when clubOwner is missing', () async {
        // Create event with CLUB organizer but null clubOwner
        // Expected: errorMessage is set
      });

      test('should clear previous owner data before loading', () async {
        // Expected: user and club are null before loading
      });

      test('should notify listeners on state changes', () async {
        var notified = false;
        eventOwnerProvider.addListener(() {
          notified = true;
        });
        // Load owner
        // Expected: Listeners are notified
      });
    });

    group('getOwnerName', () {
      test('should return user name when user owner is set', () {
        // Set user owner
        // Expected: Returns full name
      });

      test('should return club name when club owner is set', () {
        // Set club owner
        // Expected: Returns club name
      });

      test('should return "Desconocido" when no owner is set', () {
        // Expected: Returns "Desconocido"
      });
    });
  });
}

