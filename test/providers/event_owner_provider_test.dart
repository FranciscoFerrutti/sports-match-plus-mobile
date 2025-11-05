import 'package:flutter_test/flutter_test.dart';
import 'package:sportsmatch_plus/providers/event_owner_provider.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:sportsmatch_plus/models/club.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';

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
        final mockUser = User(
          id: '1',
          firstName: 'John',
          lastName: 'Doe',
          email: 'john@example.com',
          phoneNumber: '1234567890',
          country: 'Argentina',
          birthDate: '1990-01-01',
        );
        
        final mockEvent = Event(
          id: 1,
          description: 'Test Event',
          sportId: 1,
          duration: 90,
          schedule: DateTime.now(),
          location: 'Palermo',
          expertise: 1,
          remaining: 5,
          organizerType: OrganizerType.USER,
          status: EventStatus.RECRUITING.value,
          userOwner: mockUser,
        );
        
        await eventOwnerProvider.loadOwner(mockEvent);
        
        expect(eventOwnerProvider.user, mockUser);
        expect(eventOwnerProvider.club, isNull);
        expect(eventOwnerProvider.isLoading, false);
      });

      test('should load club owner when organizerType is CLUB', () async {
        final mockClub = Club(
          id: 1,
          name: 'Test Club',
          phoneNumber: '1234567890',
          email: 'club@example.com',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        final mockEvent = Event(
          id: 1,
          description: 'Test Event',
          sportId: 1,
          duration: 90,
          schedule: DateTime.now(),
          location: 'Palermo',
          expertise: 1,
          remaining: 5,
          organizerType: OrganizerType.CLUB,
          status: EventStatus.RECRUITING.value,
          clubOwner: mockClub,
        );
        
        await eventOwnerProvider.loadOwner(mockEvent);
        
        expect(eventOwnerProvider.club, mockClub);
        expect(eventOwnerProvider.user, isNull);
        expect(eventOwnerProvider.isLoading, false);
      });

      test('should set error message when userOwner is missing', () async {
        final mockEvent = Event(
          id: 1,
          description: 'Test Event',
          sportId: 1,
          duration: 90,
          schedule: DateTime.now(),
          location: 'Palermo',
          expertise: 1,
          remaining: 5,
          organizerType: OrganizerType.USER,
          status: EventStatus.RECRUITING.value,
          userOwner: null,
        );
        
        await eventOwnerProvider.loadOwner(mockEvent);
        
        expect(eventOwnerProvider.errorMessage, 'Error cargando dueño del evento');
      });
    });

    group('getOwnerName', () {
      test('should return user name when user owner is set', () {
        final mockUser = User(
          id: '1',
          firstName: 'John',
          lastName: 'Doe',
          email: 'john@example.com',
          phoneNumber: '1234567890',
          country: 'Argentina',
          birthDate: '1990-01-01',
        );
        
        final mockEvent = Event(
          id: 1,
          description: 'Test Event',
          sportId: 1,
          duration: 90,
          schedule: DateTime.now(),
          location: 'Palermo',
          expertise: 1,
          remaining: 5,
          organizerType: OrganizerType.USER,
          status: EventStatus.RECRUITING.value,
          userOwner: mockUser,
        );
        
        eventOwnerProvider.loadOwner(mockEvent);
        
        expect(eventOwnerProvider.getOwnerName(), 'John Doe');
      });

      test('should return "Desconocido" when no owner is set', () {
        expect(eventOwnerProvider.getOwnerName(), 'Desconocido');
      });
    });
  });
}
