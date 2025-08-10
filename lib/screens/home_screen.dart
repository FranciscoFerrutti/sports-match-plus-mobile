import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/providers/event_list_provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/bottom_navigation.dart';
import 'package:sportsmatch_plus/widgets/empty_state.dart';
import 'package:sportsmatch_plus/widgets/event_card.dart';
import 'package:sportsmatch_plus/screens/search_filters_screen.dart';
import 'package:sportsmatch_plus/screens/new_event_screen.dart';

// Pantalla completa (para navegación directa desde login)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  @override
  Widget build(BuildContext context) {
    final user = User(
      id: '123',
      email: 'abc@abc.com',
      birthDate: '2000-01-01',
      country: 'País de Ejemplo',
      firstName: 'Usuario',
      lastName: 'Prueba',
      phoneNumber: '1234567890',
      locations: ['Ciudad de Ejemplo'],
      matchesPlayed: 10,
      profileImageUrl: 'https://example.com/profile.jpg',
      rating: {'rate': 4.5, 'count': 20},
    );
    //context.watch<AuthProvider>().user;
    final events = context.watch<EventListProvider>().events;
    return ChangeNotifierProvider(
      create: (_) => EventListProvider()..loadEvents(user?.id ?? '', queryString: null),
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Inicio',
          actions: [
            IconButton(
              icon: const Icon(Icons.tune, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SearchFiltersScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NewEventScreen(),
                  ),
                ).then((_) {
                  setState(() {});
                });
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
                      content: Text('Evento: ${event.sport} - ${event.location}'),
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

  @override
  Widget build(BuildContext context) {
    final user = User(
      id: '123',
      email: 'abc@abc.com',
      birthDate: '2000-01-01',
      country: 'País de Ejemplo',
      firstName: 'Usuario',
      lastName: 'Prueba',
      phoneNumber: '1234567890',
      locations: ['Ciudad de Ejemplo'],
      matchesPlayed: 10,
      profileImageUrl: 'https://example.com/profile.jpg',
      rating: {'rate': 4.5, 'count': 20},
    );
        //context.watch<AuthProvider>().user;
    final events = context.watch<EventListProvider>().events;
    return ChangeNotifierProvider(
      create: (_) => EventListProvider()..loadEvents(user?.id ?? '', queryString: null),
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Inicio',
          actions: [
            IconButton(
              icon: const Icon(Icons.tune, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SearchFiltersScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NewEventScreen(),
                  ),
                ).then((_) {
                  setState(() {});
                });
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
                      content: Text('Evento: ${event.sport} - ${event.location}'),
                    ),
                  );
                },
              );
            },
          ),
        ),
      )
    );
  }
}