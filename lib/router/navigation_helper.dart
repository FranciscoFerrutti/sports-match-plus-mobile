import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';

/// Helper class para facilitar la navegación y generación de deep links
class NavigationHelper {
  /// Navega a la pantalla de detalles de un evento
  /// Usa la ruta anidada (requiere autenticación)
  static void navigateToEventDetail(BuildContext context, String eventId) {
    context.pushNamed(
      RouteNames.eventDetails,
      pathParameters: {'eventId': eventId},
    );
  }

  /// Genera un deep link para compartir un evento
  /// Formato: /event/:eventId
  /// Esta ruta es pública y no requiere autenticación
  static String generateEventDeepLink(String eventId) {
    return '/event/$eventId';
  }

  /// Navega usando un deep link de evento (público)
  static void navigateToEventDeepLink(BuildContext context, String eventId) {
    context.push('/event/$eventId');
  }

  /// Navega a la pantalla de crear nuevo evento
  static void navigateToNewEvent(BuildContext context) {
    context.pushNamed(RouteNames.newEvent);
  }

  /// Navega a la pantalla de perfil
  static void navigateToProfile(BuildContext context) {
    context.pushNamed(RouteNames.profile);
  }

  /// Navega a la pantalla de editar perfil
  static void navigateToEditProfile(BuildContext context) {
    context.pushNamed(RouteNames.editProfile);
  }

  /// Navega a la pantalla de mis eventos
  static void navigateToMyEvents(BuildContext context) {
    context.goNamed(RouteNames.myEvents);
  }

  /// Navega a la pantalla de inicio
  static void navigateToHome(BuildContext context) {
    context.goNamed(RouteNames.home);
  }

  /// Navega a la pantalla de login con un redirect opcional
  static void navigateToLogin(BuildContext context, {String? redirectPath}) {
    if (redirectPath != null) {
      context.go('/login?redirect=$redirectPath');
    } else {
      context.goNamed(RouteNames.login);
    }
  }

  /// Navega a la pantalla de registro
  static void navigateToRegister(BuildContext context) {
    context.pushNamed(RouteNames.register);
  }

  /// Navega a la pantalla de filtros de búsqueda
  static void navigateToSearchFilters(BuildContext context) {
    context.pushNamed(RouteNames.searchFilters);
  }
}

