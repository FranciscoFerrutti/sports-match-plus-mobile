import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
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

/// Centralized GoRouter configuration for app navigation.
///
/// Defines public routes (login, register, event deep link) and protected
/// routes (home, profile, events, etc.), along with auth-aware redirects.
class AppRouter {
  // Redirect function para verificar autenticación
  static String? _redirectToLoginIfNotAuthenticated(
    BuildContext context,
    GoRouterState state,
  ) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isAuthenticated = authProvider.isAuthenticated;
    final isLoginRoute = state.matchedLocation == '/login' || 
                        state.matchedLocation == '/register';
    
    // Si no está autenticado y no está en login/register, redirigir a login
    if (!isAuthenticated && !isLoginRoute) {
      // Guardar la ruta original para redirigir después del login
      final redirectPath = state.matchedLocation;
      return '/login?redirect=$redirectPath';
    }
    
    // Si está autenticado y está en login/register, redirigir a home
    if (isAuthenticated && isLoginRoute) {
      return '/home';
    }
    
    return null; // No redirect necesario
  }

  // Redirect function para rutas que requieren autenticación
  static String? _requireAuth(BuildContext context, GoRouterState state) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isAuthenticated) {
      return '/login?redirect=${state.matchedLocation}';
    }
    return null;
  }

  static GoRouter buildRouter() {
    return GoRouter(
      initialLocation: '/login',
      debugLogDiagnostics: true, // Habilitar logs de debug para ver qué está pasando
      redirect: (BuildContext context, GoRouterState state) {
        // No hacer redirect en rutas públicas
        final publicRoutes = ['/login', '/register'];
        final isPublicRoute = publicRoutes.any((route) => 
          state.matchedLocation == route);
        
        // La ruta de eventos (/event/:eventId) es pública para deep links
        final isEventDeepLink = state.matchedLocation.startsWith('/event/');
        
        if (isPublicRoute || isEventDeepLink) {
          // Si está autenticado y está en login/register, redirigir a home
          if (isPublicRoute) {
            final authProvider = Provider.of<AuthProvider>(context, listen: false);
            if (authProvider.isAuthenticated) {
              return '/home';
            }
          }
          return null;
        }
        
        return _redirectToLoginIfNotAuthenticated(context, state);
      },
      routes: [
        // ========== RUTAS PÚBLICAS ==========
        
        // Login
        GoRoute(
          name: RouteNames.login,
          path: '/login',
          builder: (context, state) {
            // Si hay un redirect query param, guardarlo para después del login
            final redirect = state.uri.queryParameters['redirect'];
            return LoginScreen(redirectPath: redirect);
          },
        ),
        
        // Register
        GoRoute(
          name: RouteNames.register,
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        
        // Deep link directo para eventos (PÚBLICO - para compartir)
        // Esta ruta también se usa para navegación interna, mantiene el ID en la URL
        GoRoute(
          name: RouteNames.eventDetailsDeepLink,
          path: '/event/:eventId',
          builder: (context, state) {
            final eventId = state.pathParameters['eventId'];
            if (eventId == null || eventId.isEmpty) {
              return const Scaffold(
                body: Center(
                  child: Text('Error: ID de evento no válido'),
                ),
              );
            }
            return EventDetailScreen(eventId: eventId);
          },
          routes: [
            // Reservation Detail como ruta anidada del evento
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
          ],
        ),

        // ========== RUTAS PROTEGIDAS (requieren autenticación) ==========
        
        // Main Navigation Screen (contenedor principal)
        GoRoute(
          name: RouteNames.mainNavigation,
          path: '/',
          redirect: _requireAuth,
          builder: (context, state) => const MainNavigationScreen(),
          routes: [
            // Home
            GoRoute(
              name: RouteNames.home,
              path: 'home',
              builder: (context, state) => const MainNavigationScreen(),
            ),

            // Profile
            GoRoute(
              name: RouteNames.profile,
              path: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),

            // Edit Profile
            GoRoute(
              name: RouteNames.editProfile,
              path: 'edit-profile',
              builder: (context, state) => const EditProfileScreen(),
            ),

            // My Events
            GoRoute(
              name: RouteNames.myEvents,
              path: 'events',
              builder: (context, state) => const MyEventsScreen(),
              routes: [
                // Event details (ruta anidada - mantiene compatibilidad)
                GoRoute(
                  name: RouteNames.eventDetails,
                  path: ':eventId',
                  builder: (context, state) {
                    final eventId = state.pathParameters['eventId'];
                    if (eventId == null || eventId.isEmpty) {
                      return const Scaffold(
                        body: Center(
                          child: Text('Error: ID de evento no válido'),
                        ),
                      );
                    }
                    return EventDetailScreen(eventId: eventId);
                  },
                ),
              ],
            ),

            // New Event
            GoRoute(
              name: RouteNames.newEvent,
              path: 'new-event',
              builder: (context, state) => const NewEventScreen(),
            ),

            // Available Courts
            GoRoute(
              name: RouteNames.availableCourts,
              path: 'available-courts',
              builder: (context, state) {
                final eventData = state.extra is Map<String, dynamic>
                    ? state.extra as Map<String, dynamic>
                    : null;
                return AvailableCourtsScreen(eventData: eventData);
              },
            ),


            // Search Filters
            GoRoute(
              name: RouteNames.searchFilters,
              path: 'search-filters',
              builder: (context, state) => const SearchFiltersScreen(),
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Página no encontrada',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                state.matchedLocation,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: const Text('Ir al inicio'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

