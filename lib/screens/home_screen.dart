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
import 'package:sportsmatch_plus/widgets/empty_state.dart';
import 'package:sportsmatch_plus/widgets/event_card.dart';
import 'package:sportsmatch_plus/providers/filter_provider.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

/// Top-level home screen entry point (for direct navigation from login).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeScreenContent();
  }
}

/// Home screen content used inside a PageView (without its own Scaffold).
class HomeScreenContent extends StatefulWidget {
  const HomeScreenContent({super.key});

  @override
  State<HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<HomeScreenContent> {
  final Logger _logger = Logger('HomeScreenContent');
  final EventListProvider _eventListProvider = EventListProvider();
  final ScrollController _scrollController = ScrollController();

  bool _isInitialized = false;
  static const int ITEMS_PER_PAGE = 10;
  List<Event> _events = [];
  List<Event> _filteredEvents = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _currentPage = 0;
  bool _hasMore = true;
  int? _selectedSportFilter; // Track selected sport filter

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

  /// Ensures sports and current user are loaded, then fetches events.
  Future<void> _initializeData() async {
    try {
      final sportProvider = context.read<SportProvider>();
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();

      if (sportProvider.sports.isEmpty) {
        await sportProvider.loadSports();
      }

      if (userProvider.user == null && authProvider.userId != 0) {
        await userProvider.loadUser(authProvider.userId.toString());
      }

      if (!mounted) return;
      setState(() {
        _isInitialized = true;
      });

      if (!mounted) return;
      await _loadEvents(reset: true);

    } catch (e, stackTrace) {
      _logger.severe('Error initializing', e, stackTrace);
      if (!mounted) return;
      setState(() {
        _isInitialized = true;
      });
    }
  }


  /// Triggers pagination when reaching 85% of the list scroll extent.
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.85) {
      if (_hasMore && !_isLoading && !_isLoadingMore) {
        _loadEvents(reset: false);
      }
    }
  }

  /// Sorts events based on user preferences (sports and locations).
  List<Event> _sortEventsByUserPreferences(List<Event> events, User? currentUser) {
    if (currentUser == null) {
      return events;
    }

    final sortedEvents = List<Event>.from(events);
    sortedEvents.sort((a, b) {
      final userSports = currentUser.sports;
      final userLocations = currentUser.locations;
      
      final aPriority = (userSports.contains(a.sportId) ? 1 : 0) +
          (userLocations.any((loc) => a.location.contains(loc)) ? 1 : 0);
      final bPriority = (userSports.contains(b.sportId) ? 1 : 0) +
          (userLocations.any((loc) => b.location.contains(loc)) ? 1 : 0);
          
      return bPriority.compareTo(aPriority);
    });
    
    return sortedEvents;
  }

  /// Fetches near events with pagination, sorting by user preferences.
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
      final authProvider = context.read<AuthProvider>();
      if (authProvider.userId == 0) {
        _logger.warning(' Usuario no autenticado, no se pueden cargar eventos.');
        return;
      }
      
      final userId = authProvider.userId;
      final filters = context.read<FilterProvider>().selectedFilters;
      final queryString = _buildQueryString(filters);

      // Ensure user is loaded before fetching events for sorting
      final userProvider = context.read<UserProvider>();
      if (userProvider.user == null && authProvider.userId != 0) {
        await userProvider.loadUser(authProvider.userId.toString());
      }

      // Use loadNearEventsPaginated for proper pagination
      final pageToLoad = reset ? 0 : _currentPage;
      final result = await _eventListProvider.loadNearEventsPaginated(
        userId.toString(), 
        page: pageToLoad,
        limit: ITEMS_PER_PAGE,
        queryString: queryString,
      );

      final newEvents = result['events'] as List<Event>;
      final hasMore = result['hasMore'] as bool;

      // Sort events based on user preferences (sports and locations)
      final currentUser = userProvider.user;
      List<Event> eventsToDisplay;
      
      if (reset) {
        // For reset, sort only the new events
        eventsToDisplay = _sortEventsByUserPreferences(List<Event>.from(newEvents), currentUser);
      } else {
        // For pagination, combine and sort the entire list to maintain proper order
        final combinedEvents = [..._events, ...newEvents];
        eventsToDisplay = _sortEventsByUserPreferences(combinedEvents, currentUser);
      }

      setState(() {
        if (reset) {
          _events = eventsToDisplay;
          _currentPage = eventsToDisplay.isNotEmpty ? 1 : 0; // After loading page 0, next page is 1
        } else {
          _events = eventsToDisplay;
          _currentPage++; // Increment for next page
        }

        _hasMore = hasMore;
        // Apply sport filter if selected
        _applySportFilter();
      });
    } catch (e, stackTrace) {
      _logger.severe('Error loading events', e, stackTrace);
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

  /// Builds the query string from active filters and optional paging.
  String _buildQueryString(Map<String, dynamic> filters, {int? page, int? limit}) {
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

  /// Applies the sport filter selection to the loaded events list.
  void _applySportFilter() {
    if (_selectedSportFilter == null) {
      _filteredEvents = _events;
    } else {
      _filteredEvents = _events.where((e) => e.sportId == _selectedSportFilter).toList();
    }
  }

  void _onSportFilterTapped(int? sportId) {
    setState(() {
      if (_selectedSportFilter == sportId) {
        _selectedSportFilter = null; // Deselect if same
      } else {
        _selectedSportFilter = sportId; // Select new
      }
      _applySportFilter();
    });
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
          child: Column(
            children: [
              // Sport Pills Filter
              Consumer<SportProvider>(
                builder: (context, sportProvider, _) {
                  if (sportProvider.sports.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    height: 70,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                    child: Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: sportProvider.sports.map((sport) {
                          final isSelected = _selectedSportFilter == sport.id;
                          return InkWell(
                            onTap: () => _onSportFilterTapped(sport.id),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.primary),
                                borderRadius: BorderRadius.circular(20),
                                color: isSelected ? AppColors.primary : Colors.white,
                              ),
                              child: Text(
                                sport.name,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : AppColors.primary,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                },
              ),
              // Events List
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
                    : _filteredEvents.isEmpty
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
                    itemCount: _filteredEvents.length +
                        (_hasMore && _filteredEvents.length >= ITEMS_PER_PAGE ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _filteredEvents.length) {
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

                      final event = _filteredEvents[index];
                      return EventCard(event: event);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
