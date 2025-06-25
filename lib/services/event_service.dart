import 'package:sportsmatch_plus/models/event.dart';

class EventService {
  static final EventService _instance = EventService._internal();
  factory EventService() => _instance;
  EventService._internal();

  final List<Event> _events = [];

  List<Event> get events => List.unmodifiable(_events);

  void addEvent(Event event) {
    _events.add(event);
  }

  void removeEvent(String eventId) {
    _events.removeWhere((event) => event.id == eventId);
  }

  List<Event> getEventsByCreator(String creatorName) {
    return _events.where((event) => event.creatorName == creatorName).toList();
  }

  Event? getEventById(String id) {
    try {
      return _events.firstWhere((event) => event.id == id);
    } catch (e) {
      return null;
    }
  }

  void clearAllEvents() {
    _events.clear();
  }
}