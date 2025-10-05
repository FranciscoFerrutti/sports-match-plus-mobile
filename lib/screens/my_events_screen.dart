import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/event_card.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/services/event_service.dart';
import 'package:sportsmatch_plus/models/event.dart';

// Pantalla completa (para navegación directa)
class MyEventsScreen extends StatelessWidget {
  const MyEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MyEventsScreenContent();
  }
}

// Contenido para usar en PageView (sin bottom navigation)
class MyEventsScreenContent extends StatefulWidget {
  const MyEventsScreenContent({super.key});

  @override
  State<MyEventsScreenContent> createState() => _MyEventsScreenContentState();
}

class _MyEventsScreenContentState extends State<MyEventsScreenContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final EventService _eventService = EventService();
  bool _isInitialized = false;

  // Created events state
  List<Event> _createdEvents = [];
  bool _isLoadingCreated = false;
  String? _createdError;
  int _createdPage = 0;
  bool _hasMoreCreated = true;
  final ScrollController _createdScrollController = ScrollController();

  // Participating events state
  List<Event> _participatingEvents = [];
  bool _isLoadingParticipating = false;
  String? _participatingError;
  int _participatingPage = 0;
  bool _hasMoreParticipating = true;
  final ScrollController _participatingScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });

    // Setup pagination listeners
    _createdScrollController.addListener(_onCreatedScroll);
    _participatingScrollController.addListener(_onParticipatingScroll);
  }

  Future<void> _initializeData() async {
    try {
      // Ensure sports are loaded first
      final sportProvider = context.read<SportProvider>();
      if (sportProvider.sports.isEmpty) {
        await sportProvider.loadSports();
      }

      // Then load user and events
      final user = context.read<UserProvider>().user;
      if (user != null) {
        await Future.wait([
          _loadCreatedEvents(user.id),
          _loadParticipatingEvents(user.id),
        ]);
      }

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      print('Error initializing my events screen: $e');
      setState(() {
        _isInitialized = true;
      });
    }
  }

  void _onCreatedScroll() {
    if (_createdScrollController.position.pixels >=
        _createdScrollController.position.maxScrollExtent * 0.8) {
      if (_hasMoreCreated && !_isLoadingCreated) {
        final user = context.read<UserProvider>().user;
        if (user != null) {
          _loadCreatedEvents(user.id, loadMore: true);
        }
      }
    }
  }

  void _onParticipatingScroll() {
    if (_participatingScrollController.position.pixels >=
        _participatingScrollController.position.maxScrollExtent * 0.8) {
      if (_hasMoreParticipating && !_isLoadingParticipating) {
        final user = context.read<UserProvider>().user;
        if (user != null) {
          _loadParticipatingEvents(user.id, loadMore: true);
        }
      }
    }
  }

  Future<void> _loadCreatedEvents(String userId, {bool loadMore = false}) async {
    if (_isLoadingCreated) return;

    setState(() {
      _isLoadingCreated = true;
      _createdError = null;
      if (!loadMore) {
        _createdEvents = [];
        _createdPage = 0;
      }
    });

    try {

      final result = await _eventService.fetchUserCreatedEvents(
        userId: userId,
        page: _createdPage,
        limit: 10, // Changed from 2 to 10 for production use
      );
      final newEvents = result['events'] as List<Event>;

      setState(() {
        if (loadMore) {
          _createdEvents.addAll(newEvents);
        } else {
          _createdEvents = newEvents;
        }

        _hasMoreCreated = result['hasMore'] ?? false;

        if (newEvents.isNotEmpty) {
          _createdPage++;
        }
      });
    } catch (e) {
      setState(() {
        _createdError = 'Error cargando eventos: $e';
      });
    } finally {
      setState(() {
        _isLoadingCreated = false;
      });
    }
  }

  Future<void> _loadParticipatingEvents(String userId,
      {bool loadMore = false}) async {
    if (_isLoadingParticipating) return;

    setState(() {
      _isLoadingParticipating = true;
      _participatingError = null;
      if (!loadMore) {
        _participatingEvents = [];
        _participatingPage = 0;
      }
    });

    // try {
    //   print('📥 Loading participating events - Page: $_participatingPage');
    //
    //   final result = await _eventService.fetchUserParticipatingEvents(
    //     userId: userId,
    //     page: _participatingPage,
    //     limit: 10,
    //   );
    //
    //   final newEvents = result['events'] as List<Event>;
    //   print('📋 Participating events count: ${newEvents.length}');
    //
    //   setState(() {
    //     if (loadMore) {
    //       _participatingEvents.addAll(newEvents);
    //     } else {
    //       _participatingEvents = newEvents;
    //     }
    //
    //     _hasMoreParticipating = result['hasMore'] ?? false;
    //
    //     if (newEvents.isNotEmpty) {
    //       _participatingPage++;
    //     }
    //   });
    // } catch (e) {
    //   print('❌ Error loading participating events: $e');
    //   setState(() {
    //     _participatingError = 'Error cargando eventos: $e';
    //   });
    // } finally {
    //   setState(() {
    //     _isLoadingParticipating = false;
    //   });
    // }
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
      appBar: const CustomAppBar(
        title: 'Mis Eventos',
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
              children: [
                _buildCreatedEventsTab(),
                _buildParticipatingEventsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreatedEventsTab() {
    // Initial loading
    if (_isLoadingCreated && _createdEvents.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    // Error state
    if (_createdError != null && _createdEvents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _createdError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final user = context.read<UserProvider>().user;
                if (user != null) {
                  _loadCreatedEvents(user.id);
                }
              },
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    // Empty state
    if (_createdEvents.isEmpty) {
      return _buildEmptyEventsList('No tienes eventos creados');
    }

    // Events list
    return RefreshIndicator(
      onRefresh: () async {
        final user = context.read<UserProvider>().user;
        if (user != null) {
          await _loadCreatedEvents(user.id);
        }
      },
      child: ListView.builder(
        controller: _createdScrollController,
        padding: const EdgeInsets.all(16),
        itemCount: _createdEvents.length + (_hasMoreCreated ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _createdEvents.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          }

          final event = _createdEvents[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: EventCard(event: event),
          );
        },
      ),
    );
  }

  Widget _buildParticipatingEventsTab() {
    // Initial loading
    if (_isLoadingParticipating && _participatingEvents.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    // Error state
    if (_participatingError != null && _participatingEvents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _participatingError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final user = context.read<UserProvider>().user;
                if (user != null) {
                  _loadParticipatingEvents(user.id);
                }
              },
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    // Empty state
    if (_participatingEvents.isEmpty) {
      return _buildEmptyEventsList('No estás anotado en ningún evento');
    }

    // Events list
    return RefreshIndicator(
      onRefresh: () async {
        final user = context.read<UserProvider>().user;
        if (user != null) {
          await _loadParticipatingEvents(user.id);
        }
      },
      child: ListView.builder(
        controller: _participatingScrollController,
        padding: const EdgeInsets.all(16),
        itemCount:
        _participatingEvents.length + (_hasMoreParticipating ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _participatingEvents.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          }

          final event = _participatingEvents[index];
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