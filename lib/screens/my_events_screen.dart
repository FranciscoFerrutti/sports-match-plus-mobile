import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/providers/event_list_provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/my_event_card.dart';
import 'package:sportsmatch_plus/widgets/event_card.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/services/reservation_service.dart';
import 'package:sportsmatch_plus/models/event.dart';

import '../constants/route_names.dart';

/// Top-level screen showing the user's created and participating events.
class MyEventsScreen extends StatelessWidget {
  const MyEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MyEventsScreenContent();
  }
}

/// Content portion for [MyEventsScreen] used inside the PageView.
class MyEventsScreenContent extends StatefulWidget {
  const MyEventsScreenContent({super.key});

  @override
  State<MyEventsScreenContent> createState() => _MyEventsScreenContentState();
}

class _MyEventsScreenContentState extends State<MyEventsScreenContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final EventListProvider _eventListProvider = EventListProvider();
  bool _isInitialized = false;

  static const int ITEMS_PER_PAGE = 4;

  // Created events state
  List<Event> _createdEvents = [];
  Map<int, bool> _eventHasReservation = {}; // Track which events have reservations
  bool _isLoadingCreated = false;
  bool _isLoadingMoreCreated = false;
  String? _createdError;
  int _createdPage = 0;
  bool _hasMoreCreated = true;
  final ScrollController _createdScrollController = ScrollController();

  // Participating events state
  List<Event> _participatingEvents = [];
  bool _isLoadingParticipating = false;
  bool _isLoadingMoreParticipating = false;
  String? _participatingError;
  int _participatingPage = 0;
  bool _hasMoreParticipating = true;
  final ScrollController _participatingScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _createdScrollController.addListener(_onCreatedScroll);
    _participatingScrollController.addListener(_onParticipatingScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initializeData();
    });
  }

  /// Ensures sports are loaded, then fetches created and participating events.
  Future<void> _initializeData() async {
    try {
      final sportProvider = context.read<SportProvider>();
      if (sportProvider.sports.isEmpty) {
        await sportProvider.loadSports();
      }

      if (!mounted) return;

      final user = context.read<UserProvider>().user;
      if (user != null) {
        await Future.wait([
          _loadCreatedEvents(user.id, reset: true),
          _loadParticipatingEvents(user.id, reset: true),
        ]);
      }

      if (!mounted) return;

      setState(() => _isInitialized = true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isInitialized = true);
    }
  }


  /// Infinite scroll handler for the Created tab.
  void _onCreatedScroll() {
    if (_createdScrollController.position.pixels >=
        _createdScrollController.position.maxScrollExtent * 0.85) {
      if (_hasMoreCreated && !_isLoadingCreated && !_isLoadingMoreCreated) {
        final user = context.read<UserProvider>().user;
        if (user != null) {
          _loadCreatedEvents(user.id, reset: false);
        }
      }
    }
  }

  /// Infinite scroll handler for the Participating tab.
  void _onParticipatingScroll() {
    if (_participatingScrollController.position.pixels >=
        _participatingScrollController.position.maxScrollExtent * 0.85) {
      if (_hasMoreParticipating &&
          !_isLoadingParticipating &&
          !_isLoadingMoreParticipating) {
        final user = context.read<UserProvider>().user;
        if (user != null) {
          _loadParticipatingEvents(user.id, reset: false);
        }
      }
    }
  }

  /// Loads events created by the user with pagination and reservation lookup.
  Future<void> _loadCreatedEvents(String userId, {required bool reset}) async {
    if (_isLoadingCreated || _isLoadingMoreCreated) return;

    if (!mounted) return;
    setState(() {
      if (reset) {
        _isLoadingCreated = true;
        _createdEvents = [];
        _createdPage = 0;
        _createdError = null;
      } else {
        _isLoadingMoreCreated = true;
      }
    });

    try {
      final result = await _eventListProvider.loadEventsByUserPaginated(
        userId.toString(),
        page: _createdPage,
        limit: ITEMS_PER_PAGE,
      );

      if (!mounted) return;

      final newEvents = result['events'] as List<Event>;
      final hasMore = result['hasMore'] ?? false;

      // Load reservations for each event and sort by date (most recent first)
      final reservationService = ReservationService();
      final eventsWithReservations = await Future.wait(
        newEvents.map((event) async {
          try {
            final reservations = await reservationService.fetchReservationsByEvent(event.id.toString());
            return {'event': event, 'hasReservation': reservations.isNotEmpty};
          } catch (e) {
            return {'event': event, 'hasReservation': false};
          }
        }),
      );

      // Store reservation info
      final reservationMap = <int, bool>{};
      final eventsList = <Event>[];
      for (var item in eventsWithReservations) {
        final event = item['event'] as Event;
        final hasReservation = item['hasReservation'] as bool;
        reservationMap[event.id] = hasReservation;
        eventsList.add(event);
      }

      // Sort by schedule date (most recent first) - reverse order
      eventsList.sort((a, b) => b.schedule.compareTo(a.schedule));

      setState(() {
        if (reset) {
          _createdEvents = eventsList;
          _eventHasReservation = reservationMap;
        } else {
          _createdEvents.addAll(eventsList);
          _eventHasReservation.addAll(reservationMap);
          // Re-sort the entire list
          _createdEvents.sort((a, b) => b.schedule.compareTo(a.schedule));
        }
        _hasMoreCreated = hasMore;
        if (newEvents.isNotEmpty) _createdPage++;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _createdError = 'Error cargando eventos: $e');
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoadingCreated = false;
        _isLoadingMoreCreated = false;
      });
    }
  }

  /// Loads events where the user participates with pagination.
  Future<void> _loadParticipatingEvents(String userId,
      {required bool reset}) async {
    if (_isLoadingParticipating || _isLoadingMoreParticipating) return;

    if (!mounted) return;
    setState(() {
      if (reset) {
        _isLoadingParticipating = true;
        _participatingEvents = [];
        _participatingPage = 0;
        _participatingError = null;
      } else {
        _isLoadingMoreParticipating = true;
      }
    });

    try {
      final result =
      await _eventListProvider.loadEventsByParticipationPaginated(
        userId,
        page: _participatingPage,
        limit: ITEMS_PER_PAGE,
      );

      if (!mounted) return;

      final newEvents = result['events'] as List<Event>;
      final hasMore = result['hasMore'] ?? false;

      // Sort by schedule date (most recent first) - reverse order
      final sortedEvents = List<Event>.from(newEvents);
      sortedEvents.sort((a, b) => b.schedule.compareTo(a.schedule));

      setState(() {
        if (reset) {
          _participatingEvents = sortedEvents;
        } else {
          _participatingEvents.addAll(sortedEvents);
          // Re-sort the entire list
          _participatingEvents.sort((a, b) => b.schedule.compareTo(a.schedule));
        }
        _hasMoreParticipating = hasMore;
        if (newEvents.isNotEmpty) _participatingPage++;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _participatingError = 'Error cargando eventos: $e');
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoadingParticipating = false;
        _isLoadingMoreParticipating = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _createdScrollController.dispose();
    _participatingScrollController.dispose();
    super.dispose();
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
        title: 'Mis Eventos',
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              context.go("/${RouteNames.newEvent}");
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            child: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.secondary,
              indicatorWeight: 3,
              labelColor: AppColors.textOnPrimary,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
                Tab(text: 'CREADOS'),
                Tab(text: 'ANOTADO'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _CreatedEventsTab(
                  events: _createdEvents,
                  eventHasReservation: _eventHasReservation,
                  isLoading: _isLoadingCreated,
                  error: _createdError,
                  hasMore: _hasMoreCreated,
                  scrollController: _createdScrollController,
                  onRefresh: () async {
                    final user = context.read<UserProvider>().user;
                    if (user != null) {
                      await _loadCreatedEvents(user.id, reset: true);
                    }
                  },
                  onRetry: () {
                    final user = context.read<UserProvider>().user;
                    if (user != null) {
                      _loadCreatedEvents(user.id, reset: true);
                    }
                  },
                  onRefetchEvent: (eventId) async {
                    final user = context.read<UserProvider>().user;
                    if (user != null) {
                      await _loadCreatedEvents(user.id, reset: true);
                    }
                  },
                ),
                _ParticipatingEventsTab(
                  events: _participatingEvents,
                  isLoading: _isLoadingParticipating,
                  error: _participatingError,
                  hasMore: _hasMoreParticipating,
                  scrollController: _participatingScrollController,
                  onRefresh: () async {
                    final user = context.read<UserProvider>().user;
                    if (user != null) {
                      await _loadParticipatingEvents(user.id, reset: true);
                    }
                  },
                  onRetry: () {
                    final user = context.read<UserProvider>().user;
                    if (user != null) {
                      _loadParticipatingEvents(user.id, reset: true);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _CreatedEventsTab extends StatefulWidget {
  final List<Event> events;
  final Map<int, bool> eventHasReservation;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final ScrollController scrollController;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final Future<void> Function(String eventId) onRefetchEvent;

  const _CreatedEventsTab({
    required this.events,
    required this.eventHasReservation,
    required this.isLoading,
    required this.error,
    required this.hasMore,
    required this.scrollController,
    required this.onRefresh,
    required this.onRetry,
    required this.onRefetchEvent,
  });

  @override
  State<_CreatedEventsTab> createState() => _CreatedEventsTabState();
}

class _CreatedEventsTabState extends State<_CreatedEventsTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // Initial loading
    if (widget.isLoading && widget.events.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    // Error state
    if (widget.error != null && widget.events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              widget.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: widget.onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    // Empty state
    if (widget.events.isEmpty) {
      return _buildEmptyEventsList('No tienes eventos creados');
    }

    // Events list with infinite scroll
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView.builder(
        key: const PageStorageKey<String>('created_events_list'),
        controller: widget.scrollController,
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: widget.events.length +
            (widget.hasMore && widget.events.length >= 4 ? 1 : 0),
        itemBuilder: (context, index) {
          // Show loading indicator at the bottom
          if (index == widget.events.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Column(
                  children: [
                    const CircularProgressIndicator(color: AppColors.primary),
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

          final event = widget.events[index];
          final hasReservation = widget.eventHasReservation[event.id] ?? false;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: MyEventCard(
              event: event,
              hasReservation: hasReservation,
              onRefetch: () => widget.onRefetchEvent(event.id.toString()),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyEventsList(String message) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.emptyStateBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.event_busy,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParticipatingEventsTab extends StatefulWidget {
  final List<Event> events;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final ScrollController scrollController;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;

  const _ParticipatingEventsTab({
    required this.events,
    required this.isLoading,
    required this.error,
    required this.hasMore,
    required this.scrollController,
    required this.onRefresh,
    required this.onRetry,
  });

  @override
  State<_ParticipatingEventsTab> createState() =>
      _ParticipatingEventsTabState();
}

class _ParticipatingEventsTabState extends State<_ParticipatingEventsTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    // Initial loading
    if (widget.isLoading && widget.events.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    // Error state
    if (widget.error != null && widget.events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              widget.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: widget.onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    // Empty state
    if (widget.events.isEmpty) {
      return _buildEmptyEventsList('No estás anotado en ningún evento');
    }

    // Events list with infinite scroll
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView.builder(
        key: const PageStorageKey<String>('participating_events_list'),
        controller: widget.scrollController,
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: widget.events.length + (widget.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          // Show loading indicator at the bottom
          if (index == widget.events.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Column(
                  children: [
                    const CircularProgressIndicator(color: AppColors.primary),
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

          final event = widget.events[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: EventCard(event: event),
          );
        },
      ),
    );
  }

  Widget _buildEmptyEventsList(String message) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.emptyStateBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.event_busy,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
