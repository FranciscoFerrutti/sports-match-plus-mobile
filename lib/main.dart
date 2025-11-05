import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/providers/fields_provider.dart';
import 'package:sportsmatch_plus/providers/filter_provider.dart';
import 'package:sportsmatch_plus/providers/reservation_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/screens/available_courts_screen.dart';
import 'package:sportsmatch_plus/screens/edit_profile_screen.dart';
import 'package:sportsmatch_plus/screens/event_detail_screen.dart';
import 'package:sportsmatch_plus/screens/login_screen.dart';
import 'package:sportsmatch_plus/screens/main_navigation_screen.dart';
import 'package:sportsmatch_plus/screens/my_events_screen.dart';
import 'package:sportsmatch_plus/screens/new_event_screen.dart';
import 'package:sportsmatch_plus/screens/profile_screen.dart';
import 'package:sportsmatch_plus/screens/register_screen.dart';
import 'package:sportsmatch_plus/screens/reservation_detail_screen.dart';
import 'package:sportsmatch_plus/screens/search_filters_screen.dart';
import 'package:sportsmatch_plus/theme/app_theme.dart';

class RestartWidget extends StatefulWidget {
  final Widget child;
  const RestartWidget({super.key, required this.child});

  static void restartApp(BuildContext context) {
    context.findAncestorStateOfType<_RestartWidgetState>()?.restartApp();
  }

  @override
  State<RestartWidget> createState() => _RestartWidgetState();
}

class _RestartWidgetState extends State<RestartWidget> {
  Key _key = UniqueKey();

  void restartApp() {
    setState(() => _key = UniqueKey());
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _key, child: widget.child);
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  runApp(
    RestartWidget(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => SportProvider()..loadSports()),
          ChangeNotifierProvider(create: (_) => FilterProvider()),
          ChangeNotifierProvider(create: (_) => EventProvider()),
          ChangeNotifierProvider(create: (_) => FieldsProvider()),
          ChangeNotifierProvider(create: (_) => ReservationProvider()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          name: RouteNames.mainNavigation,
          path: '/',
          builder: (context, state) => const MainNavigationScreen(),
          routes: [
            GoRoute(
              name: RouteNames.login,
              path: 'login',
              builder: (context, state) => const LoginScreen(),
            ),
            GoRoute(
              name: RouteNames.home,
              path: 'home',
              builder: (context, state) => const MainNavigationScreen(),
            ),
            GoRoute(
              name: RouteNames.register,
              path: 'register',
              builder: (context, state) => const RegisterScreen(),
            ),
            GoRoute(
              name: RouteNames.profile,
              path: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
            GoRoute(
              name: RouteNames.editProfile,
              path: 'edit-profile',
              builder: (context, state) => const EditProfileScreen(),
            ),
            GoRoute(
              name: RouteNames.myEvents,
              path: 'events',
              builder: (context, state) => const MyEventsScreen(),
              routes: [
                GoRoute(
                  name: RouteNames.eventDetails,
                  path: ':eventId',
                  builder: (context, state) => EventDetailScreen(
                    eventId: state.pathParameters['eventId'] ?? '',
                  ),
                ),
              ],
            ),
            GoRoute(
              name: RouteNames.newEvent,
              path: 'new-event',
              builder: (context, state) => const NewEventScreen(),
            ),
            GoRoute(
              name: RouteNames.availableCourts,
              path: 'available-courts',
              builder: (context, state) => AvailableCourtsScreen(
                eventData: state.extra is Map<String, dynamic>
                    ? state.extra as Map<String, dynamic>
                    : null,
              ),
            ),
            GoRoute(
              name: RouteNames.reservationDetail,
              path: 'reservation-detail',
              builder: (context, state) {
                final args = state.extra as Map<String, dynamic>?;
                if (args == null) {
                  return const Scaffold(
                    body: Center(
                      child: Text('Error: No se encontraron datos de la reserva'),
                    ),
                  );
                }
                return ReservationDetailScreen(
                  field: args['field'] as Field,
                  selectedSlot: args['selectedSlot'] as CourtAvailability,
                  eventData: args['eventData'] as Map<String, dynamic>?,
                  isViewOnly: args['isViewOnly'] as bool? ?? false,
                );
              },
            ),
            GoRoute(
              name: RouteNames.searchFilters,
              path: 'search-filters',
              builder: (context, state) => const SearchFiltersScreen(),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SportsMatch+',
      theme: AppTheme.lightTheme,
      routerConfig: _buildRouter(),
      debugShowCheckedModeBanner: false,
    );
  }
}
