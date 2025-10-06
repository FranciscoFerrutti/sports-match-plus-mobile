import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/providers/event_list_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/bottom_navigation.dart';
import 'package:sportsmatch_plus/widgets/empty_state.dart';
import 'package:sportsmatch_plus/widgets/event_card.dart';
import 'package:sportsmatch_plus/providers/filter_provider.dart';
import 'package:sportsmatch_plus/services/event_service.dart';
import 'package:sportsmatch_plus/models/event.dart';

// Pantalla completa (para navegación directa desde login)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Logger _logger = Logger('_HomeScreenState');
  final EventService _eventService = EventService();
  final ScrollController _scrollController = ScrollController();

  bool _isInitialized = false;

  // Pagination state
  static const int ITEMS_PER_PAGE = 10;
  List<Event> _events = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _currentPage = 0;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    try {

      final sportProvider = context.read<SportProvider>();
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();

      // Load sports first
      if (sportProvider.sports.isEmpty) {

        await sportProvider.loadSports();

      }

      // Load user if needed
      if (userProvider.user == null && authProvider.userId != null) {

        await userProvider.loadUser(authProvider.userId.toString());

      }

      setState(() {
        _isInitialized = true;
      });

      // Load initial events
      await _loadEvents(reset: true);

    } catch (e) {
      _logger.severe(' Error initializing home screen: $e');
      setState(() {
        _isInitialized = true;
      });
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.85) {
      if (_hasMore && !_isLoading && !_isLoadingMore) {
        _loadEvents(reset: false);
      }
    }
  }

  Future<void> _loadEvents({required bool reset}) async {
    if (_isLoading || _isLoadingMore) return;

    setState(() {
      if (reset) {
        _isLoading = true;
        _events = [];
        _currentPage = 0;
        _errorMessage = null;
      } else {
        _isLoadingMore = true;
      }
    });

    try {
      final userId = context.read<AuthProvider>().userId;
      final filters = context.read<FilterProvider>().selectedFilters;
      final queryString = buildQueryString(filters, page: _currentPage, limit: ITEMS_PER_PAGE );


      final newEvents = await _eventService.fetchEventsByUser(userId.toString(), queryString: queryString);


      setState(() {
        if (reset) {
          _events = newEvents;
        } else {
          _events.addAll(newEvents);
        }

        // Simple logic: if we got events, there might be more. If empty, we're done.
        _hasMore = newEvents.isNotEmpty;

        // Only increment page if we got new events
        if (newEvents.isNotEmpty) {
          _currentPage++;
        }

      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error cargando eventos: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  String buildQueryString(Map<String, dynamic> filters,
      {int? page, int? limit}) {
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
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
      body: _isLoading && _events.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null && _events.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _loadEvents(reset: true),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      )
          : _events.isEmpty
          ? const Center(
        child: EmptyState(
          message: 'No hay eventos disponibles en este momento.',
        ),
      )
          : RefreshIndicator(
        onRefresh: () => _loadEvents(reset: true),
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: _events.length + (_hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == _events.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 8),
                      Text(
                        'Cargando más eventos...',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final event = _events[index];
            return EventCard(event: event);
          },
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(
        currentIndex: 0,
      ),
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
  final EventService _eventService = EventService();
  final ScrollController _scrollController = ScrollController();

  bool _isInitialized = false;

  // Pagination state
  static const int ITEMS_PER_PAGE = 10;
  List<Event> _events = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _currentPage = 0;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    try {

      final sportProvider = context.read<SportProvider>();
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();

      // Load sports first
      if (sportProvider.sports.isEmpty) {
        await sportProvider.loadSports();
      }

      // Load user if needed
      if (userProvider.user == null && authProvider.userId != null) {
        await userProvider.loadUser(authProvider.userId.toString());
      }

      setState(() {
        _isInitialized = true;
      });

      // Load initial events
      await _loadEvents(reset: true);
    } catch (e) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.85) {
      if (_hasMore && !_isLoading && !_isLoadingMore) {
        _loadEvents(reset: false);
      }
    }
  }

  Future<void> _loadEvents({required bool reset}) async {
    if (_isLoading || _isLoadingMore) return;

    setState(() {
      if (reset) {
        _isLoading = true;
        _events = [];
        _currentPage = 0;
        _errorMessage = null;
      } else {
        _isLoadingMore = true;
      }
    });

    try {
      final userId = context.read<AuthProvider>().userId;
      final filters = context.read<FilterProvider>().selectedFilters;
      final queryString = buildQueryString(filters, page: _currentPage, limit: ITEMS_PER_PAGE);


      final newEvents = await _eventService.fetchEventsByUser(userId.toString(), queryString: queryString);


      setState(() {
        if (reset) {
          _events = newEvents;
        } else {
          _events.addAll(newEvents);
        }

        // Simple logic: if we got events, there might be more. If empty, we're done.
        _hasMore = newEvents.isNotEmpty;

        // Only increment page if we got new events
        if (newEvents.isNotEmpty) {
          _currentPage++;
        }

      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error cargando eventos: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  String buildQueryString(Map<String, dynamic> filters,
      {int? page, int? limit}) {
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
    if (!_isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        CustomAppBar(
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
        Expanded(
          child: _isLoading && _events.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null && _events.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _loadEvents(reset: true),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          )
              : _events.isEmpty
              ? const Center(
            child: EmptyState(
              message: 'No hay eventos disponibles en este momento.',
            ),
          )
              : RefreshIndicator(
            onRefresh: () => _loadEvents(reset: true),
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount:_events.length + (_hasMore && _events.length >= ITEMS_PER_PAGE ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _events.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Column(
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 8),
                          Text(
                            'Cargando más eventos...',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final event = _events[index];
                return EventCard(event: event);
              },
            ),
          ),
        ),
      ],
    );
  }
}
