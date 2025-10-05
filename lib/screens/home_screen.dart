import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/providers/event_list_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/bottom_navigation.dart';
import 'package:sportsmatch_plus/widgets/empty_state.dart';
import 'package:sportsmatch_plus/widgets/event_card.dart';
import 'package:sportsmatch_plus/providers/filter_provider.dart';

//TODO fijaerte en la app de las chicas si en esta panatalla hya un buscador de veentos o q onda la home screen  await fetchNearEvents(currUser.id, filters); ????

// Pantalla completa (para navegación directa desde login)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Logger _logger = Logger('_HomeScreenState');

  @override
  void initState() {
    super.initState();
    _init();
  }

  void _init() {

  }

  String _getSportName(BuildContext context, int sportId) {
    final sportsProvider = context.read<SportProvider>();

    try {
      final sport = sportsProvider.sports.firstWhere(
            (s) => s.id == sportId,
        orElse: () => throw Exception('Sport con id $sportId no encontrado'),
      );
      return sport.name;
    } catch (e) {
      _logger.warning('No se encontró el sport con id $sportId: $e');
      return 'Desconocido';
    }
  }

  Widget _buildHomeContent(BuildContext context) {
    final events = context.watch<EventListProvider>().events;
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Inicio',
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white),
            onPressed: () {
              context.goNamed(RouteNames.searchFilters);
            },
          ),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              context.goNamed(RouteNames.newEvent);
            },
          ),
        ],
      ),
      body: events.isEmpty
          ? const Center(
        child: EmptyState(
          message: 'No hay eventos disponibles en este momento.',
        ),
      )
          : RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: events.length,
          itemBuilder: (context, index) {
            final event = events[index];
            return EventCard(
              event: event,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Evento: ${_getSportName(context, event.sportId)} - ${event.location}'),
                  ),
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(
        currentIndex: 0,
      ),
    );
  }

  String buildQueryString(Map<String, dynamic> filters, {int? page, int? limit}) {
    final params = <String, String>{};

    if (filters['participantId'] != null && filters['participantId'] != '') {
      params['participantId'] = filters['participantId'];
    }
    if (filters['sportId'] != null && filters['sportId'] != '') {
      params['sportId'] = filters['sportId'];
    }
    if (filters['filterOut'] != null && filters['filterOut'] != '') {
      params['filterOut'] = filters['filterOut'];
    }
    if (filters['location'] != null && filters['location'] != '') {
      params['location'] = filters['location'];
    }
    if (filters['level'] != null && filters['level'] != '') {
      params['expertise'] = filters['level'];
    }
    if (filters['date'] != null && filters['date'] != '') {
      params['date'] = filters['date'];
    }
    if (filters['timeSlot'] != null && filters['timeSlot'] != '') {
      params['schedule'] = filters['timeSlot'];
    }
    if (filters['showOnlyClubs'] == true) {
      params['organizerType'] = 'club';
    }
    if (page != null) params['page'] = page.toString();
    if (limit != null) params['limit'] = limit.toString();

    return params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().userId;
    final filters = context.watch<FilterProvider>().selectedFilters;
    final queryString = buildQueryString(filters);
    return ChangeNotifierProvider(
      create: (_) => EventListProvider()..loadEvents(userId.toString(), queryString: queryString),
      child: Builder(
        builder: (context) {
          return _buildHomeContent(context);
        },
      )
    );
  }
}

// Contenido para usar en PageView (sin Scaffold)
class HomeScreenContent extends StatefulWidget {
  const HomeScreenContent({super.key});

  @override
  State<HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<HomeScreenContent> {

  String _getSportName(int sportId){
    return ""; //TODO
  }

  Widget _buildHomeContent(BuildContext context) {
    final events = context.watch<EventListProvider>().events;
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Inicio',
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white),
            onPressed: () {
              context.goNamed(RouteNames.searchFilters);
            },
          ),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              context.goNamed(RouteNames.newEvent);
            },
          ),
        ],
      ),
      body: events.isEmpty
          ? const Center(
        child: EmptyState(
          message: 'No hay eventos disponibles en este momento.',
        ),
      )
          : RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: events.length,
          itemBuilder: (context, index) {
            final event = events[index];
            return EventCard(
              event: event,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Evento: ${_getSportName(event.sportId)} - ${event.location}'),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String buildQueryString(Map<String, dynamic> filters, {int? page, int? limit}) {
    final params = <String, String>{};

    if (filters['participantId'] != null && filters['participantId'] != '') {
      params['participantId'] = filters['participantId'];
    }
    if (filters['sportId'] != null && filters['sportId'] != '') {
      params['sportId'] = filters['sportId'];
    }
    if (filters['filterOut'] != null && filters['filterOut'] != '') {
      params['filterOut'] = filters['filterOut'];
    }
    if (filters['location'] != null && filters['location'] != '') {
      params['location'] = filters['location'];
    }
    if (filters['level'] != null && filters['level'] != '') {
      params['expertise'] = filters['level'];
    }
    if (filters['date'] != null && filters['date'] != '') {
      params['date'] = filters['date'];
    }
    if (filters['timeSlot'] != null && filters['timeSlot'] != '') {
      params['schedule'] = filters['timeSlot'];
    }
    if (filters['showOnlyClubs'] == true) {
      params['organizerType'] = 'club';
    }
    if (page != null) params['page'] = page.toString();
    if (limit != null) params['limit'] = limit.toString();

    return params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().userId;
    final filters = context.watch<FilterProvider>().selectedFilters;
    final queryString = buildQueryString(filters);
    return ChangeNotifierProvider(
      create: (_) => EventListProvider()..loadEvents(userId.toString(), queryString: queryString),
      child: Builder(
        builder: (context) {
          return _buildHomeContent(context);
        },
      )
    );
  }
}